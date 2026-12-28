import com.ricemath.aerobasic.kotlin.AeroBasicException
import com.ricemath.aerobasic.kotlin.ErrorKind
import com.ricemath.aerobasic.kotlin.Measured
import com.ricemath.aerobasic.kotlin.measured
import com.ricemath.aerobasic.kotlin.naca4Thickness
import com.ricemath.aerobasic.kotlin.naca4ThicknessPropagate
import com.ricemath.aerobasic.kotlin.naca5ReflexConstants
import com.ricemath.aerobasic.kotlin.naca6LeadingEdgeRadius
import com.ricemath.aerobasic.kotlin.naca6Surface
import com.ricemath.aerobasic.kotlin.naca6Thickness
import com.ricemath.aerobasic.kotlin.naca6ThicknessMax
import com.ricemath.aerobasic.kotlin.version
import java.io.File
import java.lang.reflect.InvocationTargetException
import kotlin.math.abs
import kotlin.math.ulp

private const val FUNCTIONS_CLASS = "com.ricemath.aerobasic.kotlin.Functions"
private const val SOURCE_DIR = "kotlin/src/main/kotlin/com/ricemath/aerobasic/kotlin"
private val replayed = sortedSetOf<String>()

private fun check(condition: Boolean, message: String) {
    if (!condition) throw AssertionError(message)
}

private fun camel(name: String): String {
    val parts = name.split("_")
    return parts[0] + parts.drop(1).joinToString("") { it.replaceFirstChar(Char::uppercase) }
}

private fun dataLines(path: String): List<String> =
    File(path).readLines().filter { !it.startsWith("#") && !it.startsWith("function") && it.isNotBlank() }

private fun number(text: String): Double = when (text) {
    "nan" -> Double.NaN
    "inf" -> Double.POSITIVE_INFINITY
    "-inf" -> Double.NEGATIVE_INFINITY
    else -> text.toDouble()
}

private fun call(name: String, small: Boolean, input: MutableList<Any>): Any? {
    val types = Array<Class<*>>(input.size) { Int::class.javaPrimitiveType!! }
    for (i in input.indices) {
        val v = input[i]
        if (v is Double) {
            if (small) {
                input[i] = v.toFloat()
                types[i] = Float::class.javaPrimitiveType!!
            } else {
                types[i] = Double::class.javaPrimitiveType!!
            }
        } else if (v is DoubleArray) {
            if (small) {
                input[i] = FloatArray(v.size) { v[it].toFloat() }
                types[i] = FloatArray::class.java
            } else {
                types[i] = DoubleArray::class.java
            }
        }
    }
    val method = Class.forName(FUNCTIONS_CLASS).getMethod(camel(name), *types)
    replayed.add(method.name)
    try {
        return method.invoke(null, *input.toTypedArray())
    } catch (e: InvocationTargetException) {
        throw e.cause ?: e
    }
}

private fun flatten(value: Any?): DoubleArray = when (value) {
    null, is Unit -> DoubleArray(0)
    is DoubleArray -> value
    is FloatArray -> DoubleArray(value.size) { value[it].toDouble() }
    is Number -> doubleArrayOf(value.toDouble())
    else -> value.javaClass.recordComponents.map {
        (it.accessor.invoke(value) as Number).toDouble()
    }.toDoubleArray()
}

private fun evaluate(r: List<String>, small: Boolean): DoubleArray {
    val name = r[0]
    val a = r[3].split(",").map { number(it) }.toDoubleArray()
    val input = mutableListOf<Any>()
    var n = if (r[1].contains(":")) r[1].split(":")[1].toInt() else 0
    val te = if (r[1].startsWith("closed")) 1 else 0
    when (name) {
        "solve_dense" -> {
            n = ((Math.sqrt(1.0 + 4 * a.size) - 1) / 2).toInt()
            if (n * (n + 1) != a.size) n = 0
            input.add(a)
            input.add(n)
        }
        "hess_smith" -> {
            val nodes = (a.size - 1) / 2
            input.add(a.copyOfRange(1, a.size))
            input.add(a[0])
            input.add(DoubleArray(nodes * (nodes + 1)))
            input.add(DoubleArray(maxOf(0, nodes - 1)))
        }
        "naca4_nodes" -> {
            a.forEach { input.add(it) }
            input.add(te)
            input.add(DoubleArray(2 * (n + 1)))
        }
        else -> {
            a.forEach { input.add(it) }
            if (name in setOf("naca4_thickness", "naca4_surface", "naca4_thickness_max", "naca5_surface")) {
                input.add(te)
            }
            if (name in setOf("thin_naca4_fourier", "lifting_line", "vlm")) input.add(n)
            if (name in setOf("lifting_line", "vlm")) input.add(DoubleArray(n * (n + 1)))
        }
    }
    val result = call(name, small, input)
    if (name == "naca4_nodes") return flatten(input[input.size - 1])
    val values = flatten(result)
    if (name == "hess_smith") return values + flatten(input[3])
    return values
}

private fun ulpOf(small: Boolean): Double = if (small) 1.0f.ulp.toDouble() else 1.0.ulp

private fun replayCases(): Int {
    var count = 0
    for (small in listOf(false, true)) {
        for (line in dataLines("tests/fixtures/" + (if (small) "cases_f32.tsv" else "cases.tsv"))) {
            val r = line.split("\t")
            try {
                val result = evaluate(r, small)
                check(r[5] == "-", "expected error $line")
                val y = result[r[4].toInt()]
                val o = r[6].toDouble()
                val bound = r[8].toDouble() * ulpOf(small) * r[7].toDouble()
                check(abs(y - o) <= bound, "route O $line actual=$y")
                if (r[9] != "-") {
                    val x = r[9].toDouble()
                    check(abs(y - x) <= bound + abs(x - o), "route X $line")
                }
            } catch (e: AeroBasicException) {
                val expected = r[5].split(":")[0].replace("InvalidInput", "INVALID_INPUT")
                    .replace("NotFinite", "NOT_FINITE").replace("Singular", "SINGULAR")
                check(e.kind().name == expected, "error $line actual=$e")
            }
            count++
        }
    }
    for (line in dataLines("tests/fixtures/x38_boundary_layer.tsv")) {
        val r = line.split("\t")
        val o = r[3].toDouble()
        for (small in listOf(false, true)) {
            val input = r[2].split(",").map { it.toDouble() as Any }.toMutableList()
            val y = flatten(call(r[0], small, input))[0]
            check(abs(y - o) <= (if (small) 1e-4 else 1e-12) * abs(o), "boundary layer $line")
            count++
        }
    }
    return count
}

private fun replayFamilies(): Int {
    var count = 0
    for (file in listOf("naca5_reflexed", "naca6")) {
        for (line in dataLines("tests/data/$file.tsv")) {
            val r = line.split("\t")
            for (small in listOf(false, true)) {
                val input = mutableListOf<Any>()
                val arguments = r[2].split(",")
                for (i in arguments.indices) {
                    if (i == 0 && r[0].startsWith("naca5_reflex")) input.add(arguments[i].toInt())
                    else input.add(arguments[i].toDouble())
                }
                val constants = r[0] == "naca5_reflex_constants"
                if (constants) input.add(DoubleArray(3))
                var values = flatten(call(r[0], small, input))
                if (constants) values = flatten(input[input.size - 1])
                val want = r[4].toDouble()
                val bound = r[5].toDouble() * ulpOf(small) * maxOf(0.01, abs(want))
                check(abs(values[r[3].toInt()] - want) <= bound, "NACA family $line")
                count++
            }
        }
    }
    for (line in dataLines("tests/data/naca6_thickness.tsv")) {
        val r = line.split("\t")
        val v = r[2].split(",")
        val family = v[0].toInt()
        val t = v[1].toDouble() / 100
        val x = v[2].toDouble() / 100
        val want = r[4].toDouble()
        val tol = r[5].toDouble() * 1e-5
        check(abs(naca6Thickness(family, t, x).y() - want) <= tol, "naca6 thickness $line")
        check(
            abs(naca6Thickness(family, t.toFloat(), x.toFloat()).y() - want) <= tol + 1e-6,
            "naca6 thickness f32 $line",
        )
        count++
    }
    return count
}

private fun replayExtras() {
    check(naca6ThicknessMax(64) > 0.3, "naca6 thickness max")
    check(naca6LeadingEdgeRadius(63, 0.09) > 0, "naca6 radius")
    check(naca6Surface(64, 0.12, 1.0, 0.4, 0.5).yu() > 0, "naca6 surface")
    try {
        naca6Thickness(62, 0.12, 0.5)
        throw AssertionError("unknown 6-series family accepted")
    } catch (e: AeroBasicException) {
        check(e.kind() == ErrorKind.INVALID_INPUT, "invalid family error")
    }
    try {
        naca5ReflexConstants(210)
        throw AssertionError("unsupported reflexed designation accepted")
    } catch (e: AeroBasicException) {
        check(e.kind() == ErrorKind.INVALID_INPUT, "invalid designation error")
    }
}

private fun replayNative(path: String): Int {
    val output = ProcessBuilder(path).redirectError(ProcessBuilder.Redirect.INHERIT).start()
    val text = String(output.inputStream.readAllBytes())
    check(output.waitFor() == 0, "C reference failed")
    var count = 0
    for (row in text.lines().filter { it.isNotBlank() }) {
        val fields = row.split(" ")
        val small = fields[0].endsWith("_f32")
        val result: Double = when (fields[0].removeSuffix("_f32")) {
            "thwaites_theta" -> if (small) {
                com.ricemath.aerobasic.kotlin.thwaitesTheta(
                    floatArrayOf(0f, 0.25f, 0.5f, 1f), floatArrayOf(5f, 5f, 5f, 5f), 1e-5f,
                ).toDouble()
            } else {
                com.ricemath.aerobasic.kotlin.thwaitesTheta(
                    doubleArrayOf(0.0, 0.25, 0.5, 1.0), doubleArrayOf(5.0, 5.0, 5.0, 5.0), 1e-5,
                )
            }
            "thwaites_lambda" -> if (small) {
                com.ricemath.aerobasic.kotlin.thwaitesLambda(0.001f, 1e-5f, 0.1f).toDouble()
            } else {
                com.ricemath.aerobasic.kotlin.thwaitesLambda(0.001, 1e-5, 0.1)
            }
            "thwaites_h_cb" -> if (small) {
                com.ricemath.aerobasic.kotlin.thwaitesHCb(0.02f).toDouble()
            } else {
                com.ricemath.aerobasic.kotlin.thwaitesHCb(0.02)
            }
            "kp_delta_star_ratio" -> if (small) {
                com.ricemath.aerobasic.kotlin.kpDeltaStarRatio(0.02f).toDouble()
            } else {
                com.ricemath.aerobasic.kotlin.kpDeltaStarRatio(0.02)
            }
            "kp_theta_ratio" -> if (small) {
                com.ricemath.aerobasic.kotlin.kpThetaRatio(0.02f).toDouble()
            } else {
                com.ricemath.aerobasic.kotlin.kpThetaRatio(0.02)
            }
            "kp_wall_shear_parameter" -> if (small) {
                com.ricemath.aerobasic.kotlin.kpWallShearParameter(0.02f).toDouble()
            } else {
                com.ricemath.aerobasic.kotlin.kpWallShearParameter(0.02)
            }
            else -> throw AssertionError(fields[0])
        }
        check(result.toRawBits() == fields[1].toDouble().toRawBits(), row)
        count++
    }
    check(count == 12, "missing C reference rows")
    return count
}

private fun replay(args: Array<String>) {
    var count = replayCases() + replayFamilies()
    replayExtras()
    check(args.size > 1, "the path of the native reference program is missing")
    count += replayNative(args[1])
    val all = Class.forName(FUNCTIONS_CLASS).declaredMethods.filter { !it.isSynthetic }.map { it.name }.toSortedSet()
    val without = all.filter { it !in replayed }
    println("replay: $count reference rows PASS")
    println("replay: no reference rows in the Java replay data for ${without.size} functions: " + without.joinToString(", "))
}

private fun headerNames(): Set<String> {
    val names = sortedSetOf<String>()
    for (header in listOf("ricemath_aerobasic.h", "ricemath_aero_basic_uncertain.h")) {
        val text = File("capi/include/$header").readText()
        Regex("\\b(rm_aero_?basic_\\w+)\\(").findAll(text).forEach { names.add(it.groupValues[1]) }
    }
    return names
}

private fun coverage() {
    val names = headerNames()
    check(names.isNotEmpty(), "no C function name was found in the headers")
    val wrapper = File(SOURCE_DIR).listFiles { f -> f.name.endsWith(".kt") }!!.joinToString("\n") { it.readText() }
    val excluded = File("kotlin/not-in-this-package.tsv").readLines().filter { it.isNotBlank() }
        .map { it.split("\t") }
    for (row in excluded) check(row.size == 2 && row[1].isNotBlank(), "a line without a reason: $row")
    val listed = excluded.map { it[0] }.toSet()
    val missing = names.filter { name ->
        name !in listed && !Regex("`" + Regex.escape(name) + "`").containsMatchIn(wrapper)
    }
    check(missing.isEmpty(), "C functions with no Kotlin call and no line in not-in-this-package.tsv: $missing")
    val stale = listed.filter { it !in names }
    check(stale.isEmpty(), "not-in-this-package.tsv names functions that the headers lack: $stale")
    println("coverage: ${names.size - listed.size} C functions called, ${listed.size} listed with a reason PASS")
}

private fun expectKind(kind: ErrorKind, what: String, body: () -> Unit) {
    try {
        body()
    } catch (e: AeroBasicException) {
        check(e.kind() == kind, "$what: kind ${e.kind()}")
        return
    }
    throw AssertionError("$what: no error")
}

private fun errors() {
    expectKind(ErrorKind.INVALID_INPUT, "negative thickness") { naca4Thickness(-0.12, 0.5, 0) }
    try {
        naca4Thickness(-0.12, 0.5, 0)
    } catch (e: AeroBasicException) {
        check(e.field() == "t", "field of the error: ${e.field()}")
    }
    expectKind(ErrorKind.BAD_STD_DEV, "negative standard deviation") { measured(1.0, -1.0) }
    check(measured(2.0).stdDev == 0.0, "default standard deviation")
    val result = com.ricemath.aerobasic.kotlin.naca4Thickness(measured(0.12, 0.001), measured(0.5), 0)
    check(result.available(0), "uncertain output is available")
    check(abs(result.output(0).value() - naca4Thickness(0.12, 0.5, 0)) < 1e-15, "uncertain value")
    check(result.output(0).stdDev() > 0.0, "standard deviation is positive")
    val propagated = naca4ThicknessPropagate(doubleArrayOf(0.12, 0.5), doubleArrayOf(0.001, 0.0), te = 0)
    check(abs(propagated.output(0).stdDev() - result.output(0).stdDev()) < 1e-12, "propagate agrees")
    check(version().isNotEmpty(), "version")
    val exact: Measured = measured(1.0)
    check(exact.value == 1.0, "measured value")
}

private fun page() {
    val text = File("kotlin/README.md").readText()
    check(!text.contains("<!-- package: in preparation -->"), "the page still says in preparation")
    for (marker in listOf("<!-- kotlin-functions:begin -->", "<!-- kotlin-functions:end -->")) {
        check(text.contains(marker), "marker missing: $marker")
    }
    val names = Class.forName(FUNCTIONS_CLASS).declaredMethods.filter { !it.isSynthetic }.map { it.name }.toSortedSet()
    val rows = text.lines().filter { it.startsWith("| `") }.map { it.substringAfter("| `").substringBefore("`") }
    val absent = names.filter { name -> name.removeSuffix("Propagate") !in rows }
    check(absent.isEmpty(), "functions with no line in the table of the page: $absent")
    for (heading in listOf("## Example", "## Release notes")) check(text.contains(heading), "no $heading")
    println("page: ${rows.size} table lines for ${names.size} functions PASS")
}

fun main(args: Array<String>) {
    when (args.firstOrNull()) {
        "coverage" -> coverage()
        "replay" -> replay(args)
        "errors" -> errors()
        "page" -> page()
        else -> throw IllegalArgumentException("test name: coverage, replay, errors or page")
    }
    println("TestMain ${args[0]}: PASS")
}

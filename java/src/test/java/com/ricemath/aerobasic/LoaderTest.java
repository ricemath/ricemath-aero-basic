package com.ricemath.aerobasic;

import java.nio.file.*;
import java.nio.charset.StandardCharsets;
import java.util.*;

/** Exercises loader precedence and failure messages in fresh virtual machines. */
public final class LoaderTest {
    private LoaderTest() {}

    /** Runs subprocess probes with isolated loader settings.
     * @param args native library path, or the internal probe flag
     * @throws Exception if a loader case fails
     */
    public static void main(String[] args) throws Exception {
        if (args[0].equals("probe")) {
            try { System.out.println("version=" + AeroBasic.version()); }
            catch (UnsatisfiedLinkError e) { System.out.println(e.getMessage()); System.exit(3); }
            return;
        }
        Path library = Path.of(args[0]).toAbsolutePath();
        Path temp = Files.createTempDirectory("java-aerobasic-loader-");
        try {
            probe(library, temp, "property", 0);
            probe(library, temp, "environment", 0);
            probe(library, temp, "system", 0);
            probe(library, temp, "missing", 3);
            Path resource = temp.resolve("com/ricemath/aerobasic/native").resolve(library.getFileName());
            Files.createDirectories(resource.getParent());
            Files.copy(library, resource);
            probe(library, temp, "resource", 0);
        } finally {
            try (var paths = Files.walk(temp)) {
                for (Path path : paths.sorted(Comparator.reverseOrder()).toList()) Files.delete(path);
            }
        }
        System.out.println("LoaderTest: property, environment, resource, system, missing PASS");
    }

    private static void probe(Path library, Path temp, String mode, int expected) throws Exception {
        var command = new ArrayList<String>();
        command.add(Path.of(System.getProperty("java.home"), "bin", "java").toString());
        command.add("--enable-native-access=ALL-UNNAMED");
        command.add("-XX:-UsePerfData");
        command.add("-Djava.library.path=" + (mode.equals("system") ? library.getParent() : temp));
        if (mode.equals("property")) command.add("-Dricemath.aero-basic.lib=" + library);
        else command.add("-Dricemath.aero-basic.lib=" + temp.resolve("absent"));
        command.add("-cp");
        command.add(System.getProperty("java.class.path") + (mode.equals("resource") ? java.io.File.pathSeparator + temp : ""));
        command.add(LoaderTest.class.getName()); command.add("probe");
        var builder = new ProcessBuilder(command).redirectErrorStream(true);
        builder.environment().remove("RICEMATH_AERO_BASIC_LIB");
        if (mode.equals("property")) builder.environment().put("RICEMATH_AERO_BASIC_LIB", temp.resolve("wrong").toString());
        if (mode.equals("environment")) builder.environment().put("RICEMATH_AERO_BASIC_LIB", library.toString());
        var process = builder.start();
        String output = new String(process.getInputStream().readAllBytes(), StandardCharsets.UTF_8);
        BindingTest.check(process.waitFor() == expected, mode + ": " + output);
        BindingTest.check(expected == 0 ? output.contains("version=") : output.contains("ricemath.aero-basic.lib") && output.contains(library.getFileName().toString()), output);
    }
}

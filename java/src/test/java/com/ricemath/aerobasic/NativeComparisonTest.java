package com.ricemath.aerobasic;

import java.nio.file.*;
import java.util.*;

/** Checks functions without committed reference rows against direct C calls. */
public final class NativeComparisonTest {
    private NativeComparisonTest() {}

    /** Compares both precisions with the native reference program.
     * @param args path to the native reference executable
     * @throws Exception when a reference differs
     */
    public static void main(String[] args) throws Exception {
        var process = new ProcessBuilder(args[0]).redirectError(ProcessBuilder.Redirect.INHERIT).start();
        String output = new String(process.getInputStream().readAllBytes(), java.nio.charset.StandardCharsets.UTF_8);
        BindingTest.check(process.waitFor() == 0, "C reference failed");
        int count = 0;
        for (String row : output.lines().toList()) {
            String[] fields = row.split(" ");
            boolean small = fields[0].endsWith("_f32");
            String name = fields[0].replace("_f32", "");
            double result = switch (name) {
                case "thwaites_theta" -> small ? AeroBasic.thwaitesTheta(new float[] {0, 0.25f, 0.5f, 1}, new float[] {5, 5, 5, 5}, 1e-5f) : AeroBasic.thwaitesTheta(new double[] {0, 0.25, 0.5, 1}, new double[] {5, 5, 5, 5}, 1e-5);
                case "thwaites_lambda" -> small ? AeroBasic.thwaitesLambda(0.001f, 1e-5f, 0.1f) : AeroBasic.thwaitesLambda(0.001, 1e-5, 0.1);
                case "thwaites_h_cb" -> small ? AeroBasic.thwaitesHCb(0.02f) : AeroBasic.thwaitesHCb(0.02);
                case "kp_delta_star_ratio" -> small ? AeroBasic.kpDeltaStarRatio(0.02f) : AeroBasic.kpDeltaStarRatio(0.02);
                case "kp_theta_ratio" -> small ? AeroBasic.kpThetaRatio(0.02f) : AeroBasic.kpThetaRatio(0.02);
                case "kp_wall_shear_parameter" -> small ? AeroBasic.kpWallShearParameter(0.02f) : AeroBasic.kpWallShearParameter(0.02);
                default -> throw new AssertionError(name);
            };
            BindingTest.check(Double.doubleToLongBits(result) == Double.doubleToLongBits(Double.parseDouble(fields[1])), row);
            count++;
        }
        BindingTest.check(count == 12, "missing C reference rows");
        System.out.println("NativeComparisonTest: 12 direct C results PASS");
    }
}

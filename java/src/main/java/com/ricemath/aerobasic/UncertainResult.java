package com.ricemath.aerobasic;

import java.util.List;

/** The result of an uncertain call: its outputs and its warnings.
 * @param outputs the outputs, in order
 * @param warnings the warnings
 */
public record UncertainResult(List<UncertainOutput> outputs, List<Warning> warnings) {
    /** Copies the lists. */
    public UncertainResult {
        outputs = List.copyOf(outputs);
        warnings = List.copyOf(warnings);
    }

    /** Tells whether an output is available.
     * @param i the output index
     * @return true when the output has a standard deviation
     */
    public boolean available(int i) {
        return outputs.get(i).available();
    }

    /** Returns one output.
     * @param i the output index
     * @return the output; reading its numbers throws when it is unavailable
     */
    public UncertainOutput output(int i) {
        return outputs.get(i);
    }

    @Override
    public String toString() {
        var b = new StringBuilder();
        for (int i = 0; i < outputs.size(); i++) {
            if (i > 0) b.append("; ");
            b.append(outputs.get(i));
        }
        for (var w : warnings) b.append(" (warning: ").append(w).append(')');
        return b.toString();
    }
}

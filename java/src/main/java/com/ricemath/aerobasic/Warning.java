package com.ricemath.aerobasic;

/** A warning that names the input that causes it.
 * @param kind the warning name, for example near_limit
 * @param input the name of the affected input
 */
public record Warning(String kind, String input) {
    @Override
    public String toString() {
        return kind + ": " + input;
    }
}

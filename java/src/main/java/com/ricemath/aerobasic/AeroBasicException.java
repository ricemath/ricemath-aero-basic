package com.ricemath.aerobasic;

import java.lang.foreign.MemorySegment;
import static java.lang.foreign.ValueLayout.*;

/** An unchecked C library error with caller-owned diagnostic detail copied into Java. */
public final class AeroBasicException extends RuntimeException {
    private static final long serialVersionUID = 1L;
    /** The low-byte kind of a C error. */
    public enum Kind {
        /** ok. */
        OK,
        /** invalid input. */
        INVALID_INPUT,
        /** not finite. */
        NOT_FINITE,
        /** not converged. */
        NOT_CONVERGED,
        /** singular. */
        SINGULAR,
        /** null pointer. */
        NULL_POINTER,
        /** panic. */
        PANIC,
        /** unknown error. */
        UNKNOWN_ERROR
    }
    /** Copied C detail code field. */
    private final int code;
    /** Copied C detail set field. */
    private final int set;
    /** Copied C detail expected field. */
    private final long expected;
    /** Copied C detail found field. */
    private final long found;
    /** Copied C detail index field. */
    private final long index;
    /** Copied C detail expectedValue field. */
    private final double expectedValue;
    /** Copied C detail foundValue field. */
    private final double foundValue;
    /** Copied C detail field field. */
    private final String field;
    /** Copied C detail reason field. */
    private final String reason;
    private AeroBasicException(int code, MemorySegment d) {
        super(kindOf(code) + ": " + d.getString(48) + ": " + d.getString(80));
        this.code = code;
        set = d.get(JAVA_INT, 4);
        expected = d.get(JAVA_LONG, 8);
        found = d.get(JAVA_LONG, 16);
        index = d.get(JAVA_LONG, 24);
        expectedValue = d.get(JAVA_DOUBLE, 32);
        foundValue = d.get(JAVA_DOUBLE, 40);
        field = d.getString(48);
        reason = d.getString(80);
    }
    static AeroBasicException from(int code, MemorySegment detail) {
        return new AeroBasicException(code, detail);
    }
    static Kind kindOf(int code) {
        int k = code & 255;
        return k < Kind.values().length ? Kind.values()[k] : Kind.UNKNOWN_ERROR;
    }
    /** Returns the C detail code field.
     * @return the code field; numeric fields are present when their set bit is nonzero
     */
    public int code() { return code; }
    /** Returns the C detail set field.
     * @return the set field; numeric fields are present when their set bit is nonzero
     */
    public int set() { return set; }
    /** Returns the C detail expected field.
     * @return the expected field; numeric fields are present when their set bit is nonzero
     */
    public long expected() { return expected; }
    /** Returns the C detail found field.
     * @return the found field; numeric fields are present when their set bit is nonzero
     */
    public long found() { return found; }
    /** Returns the C detail index field.
     * @return the index field; numeric fields are present when their set bit is nonzero
     */
    public long index() { return index; }
    /** Returns the C detail expectedValue field.
     * @return the expectedValue field; numeric fields are present when their set bit is nonzero
     */
    public double expectedValue() { return expectedValue; }
    /** Returns the C detail foundValue field.
     * @return the foundValue field; numeric fields are present when their set bit is nonzero
     */
    public double foundValue() { return foundValue; }
    /** Returns the C detail field field.
     * @return the field field; numeric fields are present when their set bit is nonzero
     */
    public String field() { return field; }
    /** Returns the C detail reason field.
     * @return the reason field; numeric fields are present when their set bit is nonzero
     */
    public String reason() { return reason; }
    /** Returns the error kind.
     * @return the error kind
     */
    public Kind kind() { return kindOf(code); }
}

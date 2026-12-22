// enum-tag-overflow.slang

// Test that an implicitly derived enum tag value that doesn't fit the
// enum's tag type is diagnosed with a warning instead of silently
// wrapping around.

//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK):

// A normal enum must not produce any tag-value warnings.
enum Normal
{
    N0,
    N1,
    N2 = 5,
    N3,
}
//CHECK-NOT: implicit enum tag value

// The reported case: the implicit value of `Value2` is INT32_MAX + 1,
// which does not fit the default `int` tag type.
enum TestEnum
{
    Value1 = 2147483647, // INT32_MAX
    Value2,
//CHECK: implicitly-defined tag value of enum case 'Value2' is outside the range of the enum's tag type 'int'
}

// Every case after the wrap keeps being out of range and is diagnosed,
// while an explicit tag re-establishes the sequence.
enum WrapThenRecover
{
    W1 = 2147483647,
    W2,
//CHECK: implicitly-defined tag value of enum case 'W2' is outside the range of the enum's tag type 'int'
    W3,
//CHECK: implicitly-defined tag value of enum case 'W3' is outside the range of the enum's tag type 'int'
    W4 = 5,
    W5,
//CHECK-NOT: implicitly-defined tag value of enum case 'W5'
}

// The same wrap on an unsigned tag type.
enum WrapUInt : uint
{
    U1 = 4294967295, // UINT32_MAX
    U2,
//CHECK: implicitly-defined tag value of enum case 'U2' is outside the range of the enum's tag type 'uint'
}

// A narrow tag type wraps even sooner.
enum NarrowTag : int8_t
{
    T1 = 127, // INT8_MAX
    T2,
//CHECK: implicitly-defined tag value of enum case 'T2' is outside the range of the enum's tag type 'int8_t'
}

// The `[flags]` doubling path can overflow too.
[Flags]
enum FlagsOverflow : int
{
    F1 = 0x40000000,
    F2,
//CHECK: implicitly-defined tag value of enum case 'F2' is outside the range of the enum's tag type 'int'
}

// Crossing INT64_MAX in a `uint64_t`-tagged enum is still in range and
// must not warn; wrapping past UINT64_MAX must.
enum BigUInt64 : uint64_t
{
    B1 = 0x7FFFFFFFFFFFFFFF, // INT64_MAX
    B2, // 0x8000000000000000, still in range for uint64_t
//CHECK-NOT: implicitly-defined tag value of enum case 'B2'
    B3 = 0xFFFFFFFFFFFFFFFFULL, // UINT64_MAX
    B4,
//CHECK: implicitly-defined tag value of enum case 'B4' is outside the range of the enum's tag type 'uint64_t'
}

// Doubling a negative explicit tag stays in range for a signed tag type.
[Flags] enum NegativeFlags : int64_t
{
    G1 = -1,
    G2, // -2
//CHECK-NOT: implicitly-defined tag value of enum case 'G2'
}

// Doubling a value below -2^62 wraps past the signed domain...
[Flags] enum DoublingBelowHalf : int64_t
{
    D1 = -9223372036854775807LL, // INT64_MIN + 1
    D2,
//CHECK: implicitly-defined tag value of enum case 'D2' is outside the range of the enum's tag type 'int64_t'
}

// ...while doubling exactly -2^62 lands on INT64_MIN and stays in range.
[Flags] enum DoublingExactHalf : int64_t
{
    X1 = -4611686018427387904LL, // -2^62
    X2, // INT64_MIN
//CHECK-NOT: implicitly-defined tag value of enum case 'X2'
}


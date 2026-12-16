// An interface declares a static method with a default body that has the same
// name as an instance requirement. The conforming type inherits the instance
// method from a base struct, so lookup reaches it through a cast of `this` to
// the base struct. The witness for the static requirement must be the
// interface's default body, not a synthesized wrapper that casts the `Packed`
// argument to the base struct and calls `HitBase.value()` on it.

//TEST(compute):COMPARE_COMPUTE(filecheck-buffer=CHECK):-cpu -output-using-type

// `Hit : HitBase` uses struct inheritance, which warns that it is unstable.
#pragma warning(disable:30816)

struct Packed
{
    uint instance;
    float2 uv;
}

struct HitBase
{
    uint instance;
    float2 uv;
    float value() { return float(instance) + uv.x + uv.y; }
}

interface IHit
{
    static This unpack(Packed p);
    float value();
    static float value(Packed p) { return This.unpack(p).value(); }
}

struct Hit : HitBase, IHit
{
    static This unpack(Packed p)
    {
        Hit h;
        h.instance = p.instance;
        h.uv = p.uv;
        return h;
    }
}

float staticValue<T : IHit>(Packed p)
{
    return T.value(p);
}

//TEST_INPUT: set outputBuffer = out ubuffer(data=[0], stride=4)
RWStructuredBuffer<float> outputBuffer;

[numthreads(1, 1, 1)]
void computeMain()
{
    Packed p = { 3, float2(0.25, 0.5) };

    // CHECK: 3.75
    outputBuffer[0] = staticValue<Hit>(p);
}

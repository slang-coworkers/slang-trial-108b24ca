// An interface declares a static method with a default body that has the same
// name as an instance requirement. The conforming type overrides only the instance
// method. The witness for the static requirement must be the interface's default
// body, not a synthesized wrapper that passes the `Packed` argument as `this` of
// the instance override `Hit.value()`.

//TEST(compute):COMPARE_COMPUTE(filecheck-buffer=CHECK):-cpu -output-using-type
//TEST(compute, vulkan):COMPARE_COMPUTE(filecheck-buffer=CHECK):-vk -output-using-type
//TEST:SIMPLE(filecheck=SPV):-target spirv-asm -stage compute -entry computeMain -conformance Hit:IHit=0
//TEST:SIMPLE(filecheck=HLSL):-target hlsl -stage compute -entry computeMain -conformance Hit:IHit=0

struct Packed
{
    uint instance;
    float2 uv;
}

interface IHit
{
    static This unpack(Packed p);
    float value() { return 0.0; }
    static float value(Packed p) { return This.unpack(p).value(); }
}

struct Hit : IHit
{
    uint instance;
    float2 uv;
    static This unpack(Packed p) { return { p.instance, p.uv }; }
    override float value() { return float(instance) + uv.x + uv.y; }
}

float staticValue<T : IHit>(Packed p)
{
    return T.value(p);
}

//TEST_INPUT: set outputBuffer = out ubuffer(data=[0 0], stride=4)
//TEST_INPUT: type_conformance Hit:IHit = 0
RWStructuredBuffer<float> outputBuffer;

// SPV: OpEntryPoint

// HLSL-NOT: syn_value
// HLSL: IHit_valuex24defaultImpl
// HLSL-NOT: syn_value
// HLSL: void {{.*}}computeMain
// HLSL-NOT: syn_value

[numthreads(1, 1, 1)]
void computeMain()
{
    Packed p = { 3, float2(0.25, 0.5) };

    // CHECK: 3.75
    outputBuffer[0] = staticValue<Hit>(p);

    // CHECK: 3.75
    let dynamicHit = createDynamicObject<IHit>(0u, 0u);
    outputBuffer[1] = dynamicHit.value(p);
}

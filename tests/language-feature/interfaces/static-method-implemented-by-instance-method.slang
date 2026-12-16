// A static requirement whose first parameter is `This` can be satisfied by an
// instance method of the conforming type. The synthesized wrapper calls the
// method with its first argument as `this`. This covers a struct, a generic
// struct, an extension of a builtin type, a `[mutating]` method used for an
// `inout This` parameter, and a method inherited from a base struct.

//TEST(compute):COMPARE_COMPUTE(filecheck-buffer=CHECK):-cpu -output-using-type

// `Derived : Base` uses struct inheritance, which warns that it is unstable.
#pragma warning(disable:30816)

interface IFoo
{
    static int method(This val, int x);
}

interface IReset
{
    static void reset(inout This val, int x);
}

struct MyStruct : IFoo, IReset
{
    int v;
    int method(int x) { return v + x; }

    [mutating]
    void reset(int x) { v = x; }
}

struct Generic<T> : IFoo
{
    int v;
    int method(int x) { return v * x; }
}

extension int : IFoo
{
    int method(int x) { return this - x; }
}

struct Base
{
    int v;
    int method(int x) { return v - x * 2; }
}

struct Derived : Base, IFoo
{
}

int callMethod<T : IFoo>(T t, int x)
{
    return T.method(t, x);
}

void callReset<T : IReset>(inout T t, int x)
{
    T.reset(t, x);
}

//TEST_INPUT: set outputBuffer = out ubuffer(data=[0 0 0 0 0], stride=4)
RWStructuredBuffer<int> outputBuffer;

[numthreads(1, 1, 1)]
void computeMain()
{
    MyStruct s = { 5 };
    Generic<float> g = { 7 };
    Derived d;
    d.v = 20;

    // CHECK: 7
    outputBuffer[0] = callMethod(s, 2);

    // CHECK: 14
    outputBuffer[1] = callMethod(g, 2);

    // CHECK: 8
    outputBuffer[2] = callMethod(10, 2);

    // CHECK: 16
    outputBuffer[3] = callMethod(d, 2);

    // CHECK: 9
    callReset(s, 9);
    outputBuffer[4] = s.v;
}

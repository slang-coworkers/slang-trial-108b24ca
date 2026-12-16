// A static requirement can be satisfied by an instance method only when the
// first parameter of the requirement can be the `this` of that method. Here the
// first parameter is an `int`, so neither the instance method `Impl.getValue()`
// nor `ImplBase.getValue()`, which `InheritedImpl` inherits, satisfies the
// requirement, and there is no default implementation to use instead.

//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK): -target spirv

// `InheritedImpl : ImplBase` uses struct inheritance, which warns that it is unstable.
#pragma warning(disable:30816)

interface Base
{
    static int getValue(int x);
//CHECK:       ^^^^^^^^ see interface requirement declaration of 'getValue'
//CHECK:       ^^^^^^^^ see interface requirement declaration of 'getValue'
}

struct Impl : Base
{
    int v;

    int getValue() { return v; }
//CHECK:^^^^^^^^ interface requirement mismatch
//CHECK:^^^^^^^^ member 'getValue' does not match interface requirement.
}

struct ImplBase
{
    int v;

    int getValue() { return v; }
//CHECK:^^^^^^^^ interface requirement mismatch
//CHECK:^^^^^^^^ member 'getValue' does not match interface requirement.
}

struct InheritedImpl : ImplBase, Base
{
}

int callGet<Foo : Base>()
{
    return Foo::getValue(3);
}

RWStructuredBuffer<int> result;

[numthreads(1, 1, 1)]
void computeMain()
{
    result[0] = callGet<Impl>() + callGet<InheritedImpl>();
}

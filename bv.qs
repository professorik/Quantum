import Microsoft.Quantum.Convert.*;
import Microsoft.Quantum.Arrays.*;

@EntryPoint()
operation Main() : Unit
{
    let secrets = [
        [true, true],
        [false, false, true, false],
        [false, false, true, true],
        [true, false, false, false],
        [false, false, false, false],
        [true, false, true, false, true, false]
    ];
    for s in secrets {
        let oracle = BVOracle(s, _, _);
        let n = Length(s);
        let res = BernsteinVaziraniAlgorithm(n, oracle);
        Message($"s = {s} | res = {res}");
    }
}

operation BVOracle(s : Bool[], y : Qubit[], x : Qubit) : Unit // f_s(x) = x·s
{ 
    for i in 0 .. Length(s) - 1
    {
        if s[i]
        {
            CNOT(y[i], x);
        }
    }
}

operation BernsteinVaziraniAlgorithm(n : Int, f : (Qubit[], Qubit) => Unit) : Bool[]
{
    use (y, x) = (Qubit[n], Qubit());
    X(x);
    H(x);
    ApplyToEach(H, y);
    f(y, x);
    ApplyToEach(H, y);
    let res = ForEach(M, y);
    Reset(x);
    ResetAll(y);
    return ResultArrayAsBoolArray(res);
}

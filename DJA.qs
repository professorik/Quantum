import Microsoft.Quantum.Convert.*;
import Microsoft.Quantum.Math.*;
import Microsoft.Quantum.Arrays.*;

@EntryPoint()
operation Main() : Unit
{
    for n in [3]
    {
        let constZero = DeutschJozsaAlgorithm(n, ConstantZero);
        let constOne = DeutschJozsaAlgorithm(n, ConstantOne);
        let balEq = DeutschJozsaAlgorithm(n, BalancedEqual);
        let balNotEq = DeutschJozsaAlgorithm(n, BalancedNotEqual);
        let balXorFitstTwo = DeutschJozsaAlgorithm(n, BalancedNotEqual);
        let balEverySecond = DeutschJozsaAlgorithm(n, BalancedEverySecondBitXor);
        let balCombo = DeutschJozsaAlgorithm(n, BalancedPauliCombo);
        Message($"n={n}");
        Message($"Constant Zero. Result: {Format(constZero)}.");
        Message($"Constant One. Result: {Format(constOne)}.");
        Message($"Balanced Equal. Result: {Format(balEq)}.");
        Message($"Balanced Not Equal. Result: {Format(balNotEq)}.");
        Message("========================== new ==========================");
        Message($"Balanced Y1 Xor Y2. Result: {Format(balXorFitstTwo)}.");
        Message($"Balanced Xor for every second bit. Result: {Format(balEverySecond)}.");
        Message($"Balanced Xor with Pauli. Result: {Format(balCombo)}.");
    }
}

operation BalancedXorFirstTwo(y : Qubit[], x : Qubit) : Unit is Adj {
    CNOT(y[0], x);
    CNOT(y[1], x);
}

operation BalancedEverySecondBitXor(y : Qubit[], x : Qubit) : Unit is Adj {
    for i in 0..2..Length(y)-1 {
        CNOT(y[i], x);
    }
}

operation BalancedPauliCombo(y : Qubit[], x : Qubit) : Unit is Adj {
    X(y[0]);
    Z(y[1]);
    CNOT(y[0], x);
    CNOT(y[1], x);
}

operation DeutschJozsaAlgorithm(n : Int, f : ((Qubit[], Qubit) => Unit)) : Bool
{
    use (y, x) = (Qubit[n], Qubit());
    X(x);
    ApplyToEach(H, y);
    H(x);
    f(y, x);
    ApplyToEach(H, y);
    let allZeroes = All(ResultIsZero, ForEach(M, y));
    Reset(x);
    ResetAll(y);
    return allZeroes;
}

operation ConstantZero(y : Qubit[], x : Qubit) : Unit is Adj 
{
    I(x);
}

operation ConstantOne(y : Qubit[], x : Qubit) : Unit is Adj
{
    X(x);
}

operation BalancedEqual(y : Qubit[], x : Qubit) : Unit is Adj
{
    for qubit in y
    {
        CNOT(qubit, x);
    }
}

operation BalancedNotEqual(y : Qubit[], x : Qubit) : Unit is Adj
{
    for qubit in y
    {
        CNOT(qubit, x);
    }
    X(x);
}

function ResultIsZero(result : Result) : Bool
{
    return result == Zero;
}

function Format(result : Bool) : String
{
    return result ? "constant" | "balanced";
}

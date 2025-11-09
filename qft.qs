import Microsoft.Quantum.Convert.*;
import Microsoft.Quantum.Arrays.*;
import Microsoft.Quantum.Math.*;
import Microsoft.Quantum.Diagnostics.*;
@EntryPoint()
operation Main() : Result[]
{
    let n = 6;
    use qs = Qubit[n];
    QFT(qs);
    DumpMachine();
    //IQFT(qs);
    let res = ForEach(M, qs);
    Message($"{res}");
    ResetAll(qs);
    return res;
}

operation QFT(qs : Qubit[]) : Unit is Adj + Ctl
{
    let n = Length(qs);
    for i in 0 .. n - 1
    {
        H(qs[i]);
        for j in (i + 1) .. (n - 1)
        {
            let k = j - i + 1;
            let theta = (2.0 * PI()) / 2.0 ^ IntAsDouble(k);
            Controlled R1([qs[j]], (theta, qs[i]));
        }
    }
    for i in 0 .. (n / 2 - 1)
    {
        SWAP(qs[i], qs[n - 1 - i]);
    }
}
operation IQFT(qs : Qubit[]) : Unit is Adj + Ctl
{
    Adjoint QFT(qs);
}

import Std.Math.*;
import Microsoft.Quantum.Convert.*;
import Microsoft.Quantum.Arrays.*;
import Microsoft.Quantum.Intrinsic.*;
import Microsoft.Quantum.Canon.*;
@EntryPoint()
operation Main() : Unit {
    let N = 85;
    let a = FindBaseA(N);
    let t = Ceiling(Lg(IntAsDouble(N)));
    let denom = 2^t;
    use work = Qubit[t];
    use ctrl = Qubit[t];
    let phaseBits = Shor(ctrl, work);
    let m = ResultArrayAsInt(phaseBits);
    let r = RecoverOrderFromPhase(a, N, m, denom, 2*N);
    let ar2 = ModPowI(a, r / 2, N);
    let g1  = GreatestCommonDivisorI(ar2 - 1, N);
    let g2  = GreatestCommonDivisorI(ar2 + 1, N);
    Message($"gcd(a^(r/2) - 1, N) = {g1}");
    Message($"gcd(a^(r/2) + 1, N) = {g2}");
    ResetAll(work);
    ResetAll(ctrl);
}
operation Shor(ctrl : Qubit[], work : Qubit[]) : Result[] {
    ApplyToEach(H, ctrl);
    for k in 0 .. Length(ctrl) - 1 {
        ApplyPowUA(ctrl[k],k, work);
    }
    Adjoint ApplyQFT(ctrl);
    let res = ForEach(M, ctrl);
    ResetAll(ctrl);
    return res;
}
operation U_IncrementMod(work : Qubit[]) : Unit is Adj + Ctl {
    CNOT(work[0], work[1]);
    X(work[0]);
}
operation U_IncrementMod2(work : Qubit[]) : Unit is Adj + Ctl {
    X(work[1]);
}

operation ApplyPowUA(control : Qubit, k : Int, work : Qubit[]) : Unit {
    if (k == 0) {
        Controlled U_IncrementMod([control], work);
    } elif (k == 1) {
        Controlled U_IncrementMod2([control], work);
    } else {
        // ...
    }
}

function MultiplicativeOrderI(a : Int, N : Int, rMax : Int) : Int {
    for r in 2 .. rMax {
        if (ModPowI(a, r, N) == 1) { return r; }
    }
    return 0;
}
function FindBaseA(N : Int) : Int {
    for a in 2 .. N - 2 {
        let r = MultiplicativeOrderI(a, N, N);
        if (r == 4 and ModPowI(a, 2, N) != N - 1) {
            return a;
        }
    }
    return 0;
}
function OrderI(a : Int, N : Int, rMax : Int) : Int {
    if (GreatestCommonDivisorI(a, N) != 1) { return 0; }
    mutable r = 1;
    mutable x = a % N;
    if (x == 1) { return 1; }
    while (r < rMax) {
        set x = (x * a) % N;
        set r = r + 1;
        if (x == 1) { return r; }
    }
    return 0;
}
function ModPowI(a : Int, e : Int, m : Int) : Int {
    mutable r = 1 % m;
    mutable base = a % m;
    mutable exp  = e;
    while (exp > 0) {
        if ((exp &&& 1) == 1) { set r = (r * base) % m; }
        set base = (base * base) % m;
        set exp  = exp >>> 1;
    }
    return r;
}
function RecoverOrderFromPhase(a : Int, N : Int, m : Int, denom : Int, rMax : Int) : Int {
    for r in 2 .. rMax {
        let sNum = m * r;
        let s = (sNum + denom / 2) / denom;
        let diff = AbsI(sNum - s * denom);
        if (2 * diff <= denom) {
            if (ModPowI(a, r, N) == 1) { return r; }
        }
    }
    return 0;
}

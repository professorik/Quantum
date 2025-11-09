open Microsoft.Quantum.Intrinsic;
open Microsoft.Quantum.Canon;
open Microsoft.Quantum.Diagnostics;

@EntryPoint()
operation Main() : Unit {
    let state = 6;
    use (message, alice, bob) = (Qubit(), Qubit(), Qubit())
    {
        CodeDecode(state, message);
        EPRPair(alice, bob);
        Teleport(message, alice, bob);
        CodeDecode(state, bob);
        if (M(bob) == Zero) {
            Message($"State {state}: teleported");
        } else {
            Message($"State {state}: not teleported");
        }
    }
}

operation EPRPair(alice : Qubit, bob : Qubit) : Unit {
    H(alice);
    CNOT(alice, bob);
}

operation Teleport(message : Qubit, alice : Qubit, bob : Qubit) : Unit {
    CNOT(message, alice);
    H(message);

    let m1 = M(message);
    let m2 = M(alice);

    if (m2 == One) { X(bob); }
    if (m1 == One) { Z(bob); }

    ResetAll([message, alice]);
}

operation CodeDecode(state : Int, message : Qubit) : Unit {
    if (state == 0) {
        I(message)
    } elif (state == 1) {
        X(message);
    } elif (state == 2) {
        Z(message);
    } elif (state == 3) {
        X(message);
        Z(message);
    } elif (state == 4) {
        Y(message);
    } elif (state == 5) {
        Y(message);
        X(message);
    } elif (state == 6) {
        Y(message);
        Z(message);
    }
}

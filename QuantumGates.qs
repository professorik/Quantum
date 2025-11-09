namespace QuantumHelloWorld {

    open Microsoft.Quantum.Intrinsic;
    open Microsoft.Quantum.Canon;
    open Microsoft.Quantum.Measurement;
    open Microsoft.Quantum.Math;
    open Microsoft.Quantum.Diagnostics;

    operation RunGate(
        label: String, 
        applyControlled: (Qubit, Qubit) => Unit
    ) : Unit {
        use (q1, q2) = (Qubit(), Qubit());
        Message(label);
        X(q1);
        applyControlled(q1, q2);
        DumpMachine();
        ResetAll([q1, q2]);
    }

    operation RunCGate(
        label: String, 
        applyControlled: (Qubit[], Qubit) => Unit
    ) : Unit {
        use (q1, q2) = (Qubit(), Qubit());
        Message(label);
        X(q1);
        if (label == "After CZ:") {
            H(q2);
        }
        applyControlled([q1], q2);
        DumpMachine();
        ResetAll([q1, q2]);
    }

    operation RunRGate(
        label: String, 
        theta: Double, 
        gate: Pauli
    ) : Unit {
        use q = Qubit();
        Message(label);
        R(gate, theta, q);
        DumpMachine();
        Reset(q);
    }

    @EntryPoint()
    operation Main() : Unit {
        RunGate("After SWAP:", SWAP);
        RunGate("After CNOT:", CNOT);
        RunCGate("After CY:", Controlled Y);
        RunCGate("After CX:", Controlled X);
        RunCGate("After CZ:", Controlled Z);
        let theta = PI() / 3.0;
        RunRGate("After Rx:", theta, PauliX);
        RunRGate("After Ry:", theta, PauliY);
        RunRGate("After Rz:", theta, PauliZ);
    }
}
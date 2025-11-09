namespace Qbits {

    @EntryPoint()
    operation PauliGate() : Unit {
        use qubit = Qubit();
        H(qubit);
        let result = M(qubit);
        Message($"result of allocation qubit: {result}");
        X(qubit); //resultX == NOT result
        let resultX = M(qubit);
        X(qubit);
        Y(qubit); //resultY == NOT result
        let resultY = M(qubit);
        Y(qubit);
        Z(qubit); //resultZ == result()
        let resultZ = M(qubit);
        Message($"result of applying Pauli Gate X: {resultX}");
        Message($"result of applying Pauli Gate Y: {resultY}");
        Message($"result of applying Pauli Gate Z: {resultZ}");
        Reset(qubit);
    }
}
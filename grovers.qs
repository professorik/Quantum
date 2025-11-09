import Microsoft.Quantum.Convert.*;
import Microsoft.Quantum.Math.*;
import Microsoft.Quantum.Arrays.*;

@EntryPoint()
operation Main() : Unit {
    let bitSize = 8;
    // Для 64 біт: 
    // звичайний алгоритм O(N) ~ 2^64 = 18_446_744_073_709_551_616
    // гровера O(sqrt(N)) ~ (π / 4) * sqrt(N) = π * 2^30 ~ 3_373_259_426
    mutable err = 0;
    for solution in 0..2^bitSize-1 // і перебираємо всі можливі «вірні відповіді» від 0 до 2^bitSize - 1.
    {
        let oracle = Oracle(solution, _);
        let result = GroverSearch(bitSize, oracle);
        Message($"Очікували знайти: {solution}");
        Message($"Знайдено: {result}");
        err += AbsI(solution - result);
    }
    Message($"Абсолютна помилка: {err}");
}

operation GroverSearch(nQubits : Int, phaseOracle : Qubit[] => Unit) : Int 
{
    use qubits = Qubit[nQubits];
    let iterations = Floor(PI() / 4.0 * Sqrt(IntAsDouble(2 ^ nQubits))); // кількість ітерацій, з формули ~ (π / 4) * sqrt(N), де N = 2^nQubits.
    ApplyToEachA(H, qubits);
    for _ in 1..iterations  // Виконуємо основну частину алгоритму Гровера (крок G)
    {
        phaseOracle(qubits);
        GroversOracle(qubits);
    }
    return MeasureInteger(qubits);
}

operation GroversOracle(qubits : Qubit[]) : Unit {
    within // Блок `within ... apply` означає, що в блоці `within` виконуються операції, які будуть зворотні (Adjoint) при виході з блоку `apply`
    {
        ApplyToEachA(H, qubits); // Застосовуємо оператор Адамара (H) до всіх кубітів, потім оператор X до всіх кубітів.
        ApplyToEachA(X, qubits);
    } apply {
        // Застосовуємо оператор Controlled Z, де всі кубіти, крім останнього, є керуючими, а останній — таргетний. Якщо всі керуючі у стані |1>, застосовується фаза -1.
        Controlled Z(Most(qubits), Tail(qubits));
    }
}

operation Oracle(solution : Int, qubits : Qubit[]) : Unit is Adj // Оракул, який позначає шуканий стан, додає фазу -1 для стану, що відповідає solution.
{
    let n = Length(qubits);
    within {
        let markerBits = IntAsBoolArray(solution, n); // Отримуємо бітове представлення solution довжиною n.
        for i in 0..n-1 // Для кожного кубіта, якщо відповідний біт дорівнює 0,  застосовуємо X (інверсію), щоб підготувати цей стан до подальшого Controlled Z.
        {
            if not markerBits[i] {
                X(qubits[i]);
            }
        }
    } apply {
        Controlled Z(Most(qubits), Tail(qubits));
    }
}

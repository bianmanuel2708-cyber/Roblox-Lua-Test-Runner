-- Test_Math
return function(ctx)
    ctx:Log("Iniciando pruebas matemáticas.")

    local a, b = 20, 10
    assert(a + b == 30, "Error en la suma")
    ctx:Log("Suma: correcta.")

    if ctx:CheckCancelled() then return end

    assert(a - b == 10, "Error en la resta")
    ctx:Log("Resta: correcta.")

    assert(a * b == 200, "Error en la multiplicación")
    ctx:Log("Multiplicación: correcta.")

    assert(a / b == 2, "Error en la división")
    ctx:Log("División: correcta.")
end
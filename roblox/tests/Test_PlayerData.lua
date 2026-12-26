-- Test_PlayerData
-- Solo usa datos ficticios en memoria; no modifica jugadores ni DataStore.
return function(ctx)
    ctx:Log("Iniciando pruebas de datos ficticios.")

    local testData = {
        Name = "TestPlayer",
        Level = 5,
        Coins = 100
    }

    assert(testData.Name == "TestPlayer", "Nombre incorrecto")
    ctx:Log("Nombre: correcto.")

    if ctx:CheckCancelled() then return end

    assert(testData.Level == 5, "Nivel incorrecto")
    ctx:Log("Nivel: correcto.")

    assert(testData.Coins == 100, "Monedas incorrectas")
    ctx:Log("Monedas: correctas.")

    testData.Level += 1
    assert(testData.Level == 6, "No se pudo actualizar el nivel")
    ctx:Log("Actualización de nivel: correcta.")
end
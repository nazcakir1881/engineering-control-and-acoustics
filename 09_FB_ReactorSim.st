FUNCTION_BLOCK FB_ReactorSim
VAR_INPUT
    bHeatUpTest      : BOOL := FALSE; // Sıcaklık artışı senaryosunu başlatır
    bScramActive     : BOOL := FALSE; // Kontrol çubukları düştü mü?
    bPlugCoolingCut  : BOOL := FALSE; // Tapa soğutması kesildi mi?
    bManualDrain     : BOOL := FALSE; // Manuel acil boşaltma butonu
    bResetSim        : BOOL := FALSE; // Simülasyonu başlangıç değerine döndür
END_VAR
VAR_OUTPUT
    rCoreTemp1, rCoreTemp2, rCoreTemp3 : REAL; // 3 kanallı çekirdek sıcaklığı (°C)
    rPress1, rPress2, rPress3          : REAL; // 3 kanallı sistem basıncı (bar)
    rPlugTemp                          : REAL; // Donma tapası lokal sıcaklığı (°C)
    rDrainTankLevel                    : REAL; // Boşaltma tankı seviyesi (%)
    bPlugMelted                        : BOOL; // Tapa fiziksel olarak eridi mi?
END_VAR
VAR
    rBaseTemp  : REAL := 650.0;
    rBasePress : REAL := 3.5;
    iTick      : INT := 0;
    rOsc       : REAL;
END_VAR


iTick := iTick + 1;
rOsc := SIN(INT_TO_REAL(iTick) * 0.2) * 0.4;

IF bResetSim THEN
    rBaseTemp       := 650.0;
    rBasePress      := 3.5;
    rPlugTemp       := 380.0; // Katı tuz bölgesi (< 500°C)
    rDrainTankLevel := 5.0;   // Başlangıç taban seviyesi (%)
    bPlugMelted     := FALSE;
ELSE
    // 1. Çekirdek Sıcaklık ve Basınç Dinamiği
    IF bHeatUpTest AND NOT bPlugMelted THEN
        IF NOT bScramActive THEN
            rBaseTemp  := rBaseTemp + 1.2;  // Scram öncesi hızlı sıcaklık artışı
            rBasePress := rBasePress + 0.02;
        ELSE
            rBaseTemp  := rBaseTemp + 0.4;  // Scram sonrası artık ısı (decay heat) artışı
            rBasePress := rBasePress + 0.005;
        END_IF
    ELSIF bPlugMelted THEN
        // Tuz tanka aktıkça çekirdek sıcaklığı ve basıncı düşer
        IF rBaseTemp > 450.0 THEN rBaseTemp := rBaseTemp - 1.5; END_IF
        IF rBasePress > 1.0 THEN rBasePress := rBasePress - 0.03; END_IF
    END_IF

    // 2. Donma Tapası Termal Dinamiği (Erime Noktası: 500°C)
    IF bPlugCoolingCut OR bManualDrain THEN
        IF rPlugTemp < 620.0 THEN
            rPlugTemp := rPlugTemp + 2.5; // Soğutma kesilince tapa ısınır
        END_IF
    ELSE
        IF rPlugTemp > 380.0 THEN
            rPlugTemp := rPlugTemp - 1.0; // Aktif soğutma tapayı katı tutar
        END_IF
    END_IF

    bPlugMelted := (rPlugTemp >= 500.0);

    // 3. Boşaltma Tankı Dolum Dinamiği
    IF bPlugMelted AND (rDrainTankLevel < 92.0) THEN
        rDrainTankLevel := rDrainTankLevel + 0.8; // Yerçekimi ile tanka akış
    END_IF
END_IF

// 3 Yedekli Sensör Çıkışları
rCoreTemp1 := rBaseTemp + rOsc;
rCoreTemp2 := rBaseTemp - rOsc;
rCoreTemp3 := rBaseTemp + (rOsc * 0.5);

rPress1 := rBasePress + (rOsc * 0.02);
rPress2 := rBasePress - (rOsc * 0.02);
rPress3 := rBasePress;

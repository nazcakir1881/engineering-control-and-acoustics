FUNCTION_BLOCK FB_CascadeProtection
VAR_INPUT
    rT1, rT2, rT3    : REAL;
    rP1, rP2, rP3    : REAL;
    bManualEmergency : BOOL; // Manuel acil boşaltma
    bOperatorReset   : BOOL; // Operatör reset komutu
END_VAR
VAR_OUTPUT
    bScramTrip       : BOOL; // Kademe 1: Gravity Scram kilitli çıkışı
    bPlugCutTrip     : BOOL; // Kademe 2: Donma tapası soğutma kesme çıkışı
    bRodsInserted    : BOOL; // Kontrol çubukları çekirdeğe düştü mü?
    tScramElapsed    : TIME; // Zamanlayıcı 1 geçen süre
    tPlugElapsed     : TIME; // Zamanlayıcı 2 geçen süre
END_VAR
VAR
    bT_S1, bT_S2, bT_S3 : BOOL;
    bP_S1, bP_S2, bP_S3 : BOOL;
    bT_D1, bT_D2, bT_D3 : BOOL;
    b2oo3_ScramCond     : BOOL;
    b2oo3_DrainCond     : BOOL;
    tonScram            : TON;
    tonPlug             : TON;
    srScram             : SR;
    srPlug              : SR;
    bSafeToReset        : BOOL;
END_VAR


// 1. Kademe 1 (Gravity Scram) Eşik Kontrolleri (T >= 700°C veya P >= 5.0 bar)
bT_S1 := (rT1 >= 700.0); bT_S2 := (rT2 >= 700.0); bT_S3 := (rT3 >= 700.0);
bP_S1 := (rP1 >= 5.0);   bP_S2 := (rP2 >= 5.0);   bP_S3 := (rP3 >= 5.0);

b2oo3_ScramCond := ((bT_S1 AND bT_S2) OR (bT_S2 AND bT_S3) OR (bT_S1 AND bT_S3)) OR
                   ((bP_S1 AND bP_S2) OR (bP_S2 AND bP_S3) OR (bP_S1 AND bP_S3));

// Onay Zamanlayıcısı (1 saniye)
tonScram(IN := b2oo3_ScramCond, PT := T#1S);
tScramElapsed := tonScram.ET;

// 2. Kademe 2 (Donma Tapası Açma) Eşik Kontrolü (T >= 750°C)
bT_D1 := (rT1 >= 750.0); bT_D2 := (rT2 >= 750.0); bT_D3 := (rT3 >= 750.0);
b2oo3_DrainCond := (bT_D1 AND bT_D2) OR (bT_D2 AND bT_D3) OR (bT_D1 AND bT_D3);

// Onay Zamanlayıcısı (3 saniye - sadece Scram aktifse devreye girer)
tonPlug(IN := (b2oo3_DrainCond AND srScram.Q1), PT := T#3S);
tPlugElapsed := tonPlug.ET;

// 3. Histerezis ve Reset Kilitleme Koşulu (Sıcaklık < 660°C olmalı)
bSafeToReset := bOperatorReset AND (rT1 < 660.0) AND (rT2 < 660.0);

// SR Kilit (Latch) Blokları
srScram(SET1 := (tonScram.Q OR bManualEmergency), RESET := bSafeToReset);
srPlug(SET1  := (tonPlug.Q  OR bManualEmergency), RESET := bSafeToReset);

bScramTrip    := srScram.Q1;
bRodsInserted := srScram.Q1;
bPlugCutTrip  := srPlug.Q1;

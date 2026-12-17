FUNCTION_BLOCK FB_DrainMonitor
VAR_INPUT
    rTankLevel      : REAL;
    rCoreTemp       : REAL;
    bPlugMelted     : BOOL;
END_VAR
VAR_OUTPUT
    bDrainingActive : BOOL; // Tahliye akışı devam ediyor
    bTankHighLevel  : BOOL; // Tank seviyesi kritik (> %85)
    bSubcriticalOK  : BOOL; // Tank kritik altı güvenli soğutma durumunda
END_VAR

bDrainingActive := bPlugMelted AND (rTankLevel < 90.0);
bTankHighLevel  := (rTankLevel >= 85.0);
bSubcriticalOK  := bPlugMelted AND (rCoreTemp < 650.0);

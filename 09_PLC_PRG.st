PROGRAM PLC_PRG
VAR
    fbReactor : FB_ReactorSim;
    fbProt    : FB_CascadeProtection;
    fbDrain   : FB_DrainMonitor;
END_VAR


fbReactor(
    bScramActive    := fbProt.bScramTrip,
    bPlugCoolingCut := fbProt.bPlugCutTrip
);

fbProt(
    rT1 := fbReactor.rCoreTemp1,
    rT2 := fbReactor.rCoreTemp2,
    rT3 := fbReactor.rCoreTemp3,
    rP1 := fbReactor.rPress1,
    rP2 := fbReactor.rPress2,
    rP3 := fbReactor.rPress3
);

fbDrain(
    rTankLevel  := fbReactor.rDrainTankLevel,
    rCoreTemp   := fbReactor.rCoreTemp1,
    bPlugMelted := fbReactor.bPlugMelted
);

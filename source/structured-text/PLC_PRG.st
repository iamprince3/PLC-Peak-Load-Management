PROGRAM PLC_PRG

VAR

    // Simulated meter inputs
    aRaw : ARRAY[1..5] OF INT :=
        [10000, 10000, 10000, 10000, 10000];

    // Department rated power
    aRatedKW : ARRAY[1..5] OF REAL :=
        [250.0, 180.0, 200.0, 120.0, 100.0];

    // Individual measured power
    aPowerKW : ARRAY[1..5] OF REAL;

    // Five independent meter instances
    aMeter : ARRAY[1..5] OF FB_AnalogMeter;

    // Demand monitoring
    rTotalDemandKW : REAL;
    rDemandLimitKW : REAL := 700.0;
    rExcessDemandKW : REAL;
    rSumKW : REAL;

    // Diagnostic signals
    xDemandValid : BOOL;
    xMeterFault : BOOL;
    xOverLimit : BOOL;

    i : INT;

END_VAR

rSumKW := 0.0;
xDemandValid := TRUE;


// Calculate individual department power

FOR i := 1 TO 5 DO

    aMeter[i](
        iRaw := aRaw[i],
        rRatedKW := aRatedKW[i]
    );

    aPowerKW[i] := aMeter[i].rMeasuredKW;

    IF aMeter[i].xValid THEN

        rSumKW := rSumKW + aPowerKW[i];

    ELSE

        xDemandValid := FALSE;

    END_IF;

END_FOR;


// Validate total demand

xMeterFault := NOT xDemandValid;


// Calculate demand status

IF xDemandValid THEN

    rTotalDemandKW := rSumKW;

    xOverLimit :=
        rTotalDemandKW > rDemandLimitKW;

    rExcessDemandKW :=
        MAX(
            0.0,
            rTotalDemandKW - rDemandLimitKW
        );

ELSE

    rTotalDemandKW := -1.0;
    rExcessDemandKW := -1.0;
    xOverLimit := FALSE;

END_IF;
// Integrated peak demand experiment
// Operator ladder logic
PRG_OperatorLD();

// Peak load management
PRG_Experiment();

// System diagnostics
PRG_Diagnostics();

// Execute peak load management
PRG_Experiment();


// Execute system diagnostics
PRG_Diagnostics();
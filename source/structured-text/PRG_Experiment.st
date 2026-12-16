PROGRAM PRG_Experiment
VAR
    // Operator commands
    xRun : BOOL;
    xReset : BOOL;
    xStepRequest : BOOL;

    fbStep : R_TRIG;

    // Experiment status
    xTick : BOOL;
    xFinished : BOOL;
    xConfigError : BOOL;

    nMinute : INT := 0;
    i : INT;

    // Demand configuration
    rNextLimitKW : REAL := 700.0;
    rActiveLimitKW : REAL := 700.0;

    // Original 20 industrial loads
    aRatedKW : ARRAY[1..20] OF REAL :=
    [
        80.0, 70.0, 60.0, 40.0,
        60.0, 50.0, 40.0, 30.0,
        80.0, 60.0, 40.0, 20.0,
        45.0, 35.0, 25.0, 15.0,
        40.0, 30.0, 20.0, 10.0
    ];

    // Protected load classification
    aProtected : ARRAY[1..20] OF BOOL :=
    [
        TRUE, FALSE, FALSE, FALSE,
        TRUE, FALSE, FALSE, FALSE,
        TRUE, FALSE, FALSE, FALSE,
        TRUE, FALSE, FALSE, FALSE,
        TRUE, FALSE, FALSE, FALSE
    ];

    aArrival : ARRAY[1..20] OF BOOL;

    // Three independent controllers
    Baseline : FB_PeakScenario;
    Priority : FB_PeakScenario;
    Adaptive : FB_PeakScenario;

    // Comparative analytics
    rPriorityReductionPct : REAL;
    rAdaptiveReductionPct : REAL;
    xAllBalancesOK : BOOL;

END_VAR

// ==========================================
// SECTION 01 - OPERATOR COMMAND INTERFACE
// ==========================================

xReset := PRG_OperatorLD.xResetPB;

xRun :=
    PRG_OperatorLD.xRunCmd AND
    NOT xFinished AND
    NOT xReset;

xStepRequest :=
    PRG_OperatorLD.xStepPulse AND
    NOT PRG_OperatorLD.xRunCmd AND
    NOT PRG_OperatorLD.xStopPB AND
    NOT PRG_OperatorLD.xResetPB;


// ==========================================
// SECTION 02 - RESET MANAGEMENT
// ==========================================

IF xReset THEN

    nMinute := 0;

    xFinished := FALSE;

    xRun := FALSE;

    rActiveLimitKW := rNextLimitKW;

END_IF;


// ==========================================
// SECTION 03 - CONFIGURATION VALIDATION
// ==========================================

xConfigError :=
    rActiveLimitKW <= 0.0;

IF xConfigError THEN

    xRun := FALSE;

END_IF;


// ==========================================
// SECTION 04 - SINGLE STEP DETECTION
// ==========================================

fbStep(CLK := xStepRequest);


// ==========================================
// SECTION 05 - SIMULATION CLOCK
// ==========================================

xTick :=
    NOT xReset AND
    NOT xFinished AND
    NOT xConfigError AND
    (nMinute < 60) AND
    (xRun OR fbStep.Q);


IF xTick THEN

    nMinute := nMinute + 1;

END_IF;


// ==========================================
// SECTION 06 - COMMON WORKLOAD GENERATOR
// ==========================================

FOR i := 1 TO 20 DO

    aArrival[i] :=
        xTick AND
        (
            aProtected[i]

            OR

            (
                (nMinute >= 1) AND
                (nMinute <= 15)
            )

            OR

            (
                (nMinute >= 31) AND
                (nMinute <= 45)
            )
        );

END_FOR;


// ==========================================
// SECTION 07 - BASELINE CONTROLLER
// ==========================================

Baseline(
    xReset := xReset,
    xTick := xTick,
    iMode := 0,
    rLimitKW := rActiveLimitKW,
    aRatedKW := aRatedKW,
    aProtected := aProtected,
    aArrival := aArrival
);


// ==========================================
// SECTION 08 - FIXED PRIORITY CONTROLLER
// ==========================================

Priority(
    xReset := xReset,
    xTick := xTick,
    iMode := 1,
    rLimitKW := rActiveLimitKW,
    aRatedKW := aRatedKW,
    aProtected := aProtected,
    aArrival := aArrival
);


// ==========================================
// SECTION 09 - ADAPTIVE CONTROLLER
// ==========================================

Adaptive(
    xReset := xReset,
    xTick := xTick,
    iMode := 2,
    rLimitKW := rActiveLimitKW,
    aRatedKW := aRatedKW,
    aProtected := aProtected,
    aArrival := aArrival
);


// ==========================================
// SECTION 10 - PEAK REDUCTION ANALYTICS
// ==========================================

IF Baseline.rPeakKW > 0.0 THEN

    rPriorityReductionPct :=
        100.0 *
        (
            Baseline.rPeakKW -
            Priority.rPeakKW
        )
        / Baseline.rPeakKW;


    rAdaptiveReductionPct :=
        100.0 *
        (
            Baseline.rPeakKW -
            Adaptive.rPeakKW
        )
        / Baseline.rPeakKW;

ELSE

    rPriorityReductionPct := 0.0;

    rAdaptiveReductionPct := 0.0;

END_IF;


// ==========================================
// SECTION 11 - ENERGY BALANCE VALIDATION
// ==========================================

xAllBalancesOK :=
    Baseline.xBalanceOK AND
    Priority.xBalanceOK AND
    Adaptive.xBalanceOK;


// ==========================================
// SECTION 12 - EXPERIMENT COMPLETION
// ==========================================

IF nMinute >= 60 THEN

    xFinished := TRUE;

    xRun := FALSE;

END_IF;
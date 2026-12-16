FUNCTION_BLOCK FB_PeakScenario

VAR_INPUT
    xReset : BOOL;
    xTick : BOOL;
    iMode : INT;

    rLimitKW : REAL;

    aRatedKW : ARRAY[1..20] OF REAL;
    aProtected : ARRAY[1..20] OF BOOL;
    aArrival : ARRAY[1..20] OF BOOL;
END_VAR

VAR_OUTPUT

    aOn : ARRAY[1..20] OF BOOL;
    aPowerKW : ARRAY[1..20] OF REAL;
    aPending : ARRAY[1..20] OF DINT;

    rDemandKW : REAL;
    rPeakKW : REAL;
    rPeak15mKW : REAL;

    rRequestedKWh : REAL;
    rDeliveredKWh : REAL;
    rPendingKWh : REAL;

    rCompletionPct : REAL;
    rBalanceErrorKWh : REAL;

    nPendingTotal : DINT;
    nWaitJobMinutes : DINT;
    nViolationMinutes : DINT;

    xOverLimit : BOOL;
    xInfeasible : BOOL;
    xBalanceOK : BOOL;

END_VAR

VAR

    aMeter : ARRAY[1..20] OF FB_AnalogMeter;
    aTried : ARRAY[1..20] OF BOOL;

    i : INT;
    iPass : INT;
    iPick : INT;
    iRaw : INT;

    rScore : REAL;
    rBestScore : REAL;
    rSelectedKW : REAL;

    rBlockSum : REAL;
    nBlockSamples : INT;

END_VAR

// RESET ALL SIMULATION DATA

IF xReset THEN

    FOR i := 1 TO 20 DO

        aOn[i] := FALSE;
        aPowerKW[i] := 0.0;
        aPending[i] := 0;
        aTried[i] := FALSE;

    END_FOR;

    rDemandKW := 0.0;
    rPeakKW := 0.0;
    rPeak15mKW := 0.0;

    rRequestedKWh := 0.0;
    rDeliveredKWh := 0.0;
    rPendingKWh := 0.0;

    rCompletionPct := 0.0;
    rBalanceErrorKWh := 0.0;

    nPendingTotal := 0;
    nWaitJobMinutes := 0;
    nViolationMinutes := 0;

    rBlockSum := 0.0;
    nBlockSamples := 0;

    xOverLimit := FALSE;
    xInfeasible := FALSE;
    xBalanceOK := TRUE;


// EXECUTE ONE SIMULATED MINUTE

ELSIF xTick THEN

    rSelectedKW := 0.0;
    rDemandKW := 0.0;


// NETWORK 01 - WORKLOAD REGISTRATION

    FOR i := 1 TO 20 DO

        aOn[i] := FALSE;
        aTried[i] := FALSE;

        IF aArrival[i] THEN

            rRequestedKWh :=
                rRequestedKWh + aRatedKW[i] / 60.0;

            IF NOT aProtected[i] THEN
                aPending[i] := aPending[i] + 1;
            END_IF;

        END_IF;


// NETWORK 02 - PROTECTED LOADS

        IF aProtected[i] AND aArrival[i] THEN

            aOn[i] := TRUE;

            rSelectedKW :=
                rSelectedKW + aRatedKW[i];

        END_IF;

    END_FOR;

    xInfeasible := rSelectedKW > rLimitKW;


// NETWORK 03 - BASELINE CONTROLLER

    IF iMode = 0 THEN

        FOR i := 1 TO 20 DO

            IF NOT aProtected[i]
               AND (aPending[i] > 0) THEN

                aOn[i] := TRUE;

                rSelectedKW :=
                    rSelectedKW + aRatedKW[i];

            END_IF;

        END_FOR;


// NETWORK 04 - OPTIMIZED CONTROLLER

    ELSE

        FOR iPass := 1 TO 20 DO

            iPick := 0;
            rBestScore := -1000000.0;

            FOR i := 1 TO 20 DO

                IF NOT aProtected[i]
                   AND NOT aTried[i]
                   AND (aPending[i] > 0) THEN

                    // Fixed priority
                    rScore := INT_TO_REAL(21 - i);

                    // Adaptive backlog priority
                    IF iMode = 2 THEN

                        rScore := rScore
                            + 10.0
                            * DINT_TO_REAL(aPending[i]);

                    END_IF;

                    IF rScore > rBestScore THEN

                        rBestScore := rScore;
                        iPick := i;

                    END_IF;

                END_IF;

            END_FOR;


// NETWORK 05 - CAPACITY CHECK

            IF iPick > 0 THEN

                aTried[iPick] := TRUE;

                IF NOT xInfeasible
                   AND (
                       rSelectedKW
                       + aRatedKW[iPick]
                       <= rLimitKW
                   ) THEN

                    aOn[iPick] := TRUE;

                    rSelectedKW :=
                        rSelectedKW
                        + aRatedKW[iPick];

                END_IF;

            END_IF;

        END_FOR;

    END_IF;


// NETWORK 06 - VIRTUAL METER MEASUREMENT

    FOR i := 1 TO 20 DO

        IF aOn[i] THEN

            iRaw := 10000;

            IF NOT aProtected[i] THEN
                aPending[i] := aPending[i] - 1;
            END_IF;

        ELSE

            iRaw := 0;

        END_IF;

        aMeter[i](
            iRaw := iRaw,
            rRatedKW := aRatedKW[i]
        );

        aPowerKW[i] := aMeter[i].rMeasuredKW;

        rDemandKW :=
            rDemandKW + aPowerKW[i];

    END_FOR;


// NETWORK 07 - DEMAND AND ENERGY METRICS

    rPeakKW := MAX(rPeakKW, rDemandKW);

    rDeliveredKWh :=
        rDeliveredKWh + rDemandKW / 60.0;

    xOverLimit := rDemandKW > rLimitKW;

    IF xOverLimit THEN

        nViolationMinutes :=
            nViolationMinutes + 1;

    END_IF;


// NETWORK 08 - 15-MINUTE BLOCK DEMAND

    rBlockSum := rBlockSum + rDemandKW;
    nBlockSamples := nBlockSamples + 1;

    IF nBlockSamples >= 15 THEN

        rPeak15mKW := MAX(
            rPeak15mKW,
            rBlockSum / 15.0
        );

        rBlockSum := 0.0;
        nBlockSamples := 0;

    END_IF;


// NETWORK 09 - PENDING WORKLOAD ANALYSIS

    rPendingKWh := 0.0;
    nPendingTotal := 0;

    FOR i := 1 TO 20 DO

        nPendingTotal :=
            nPendingTotal + aPending[i];

        rPendingKWh :=
            rPendingKWh
            + DINT_TO_REAL(aPending[i])
            * aRatedKW[i] / 60.0;

    END_FOR;

    nWaitJobMinutes :=
        nWaitJobMinutes + nPendingTotal;


// NETWORK 10 - COMPLETION AND CONSERVATION

    IF rRequestedKWh > 0.0 THEN

        rCompletionPct :=
            100.0
            * rDeliveredKWh
            / rRequestedKWh;

    END_IF;

    rBalanceErrorKWh :=
        rRequestedKWh
        - rDeliveredKWh
        - rPendingKWh;

    xBalanceOK :=
        ABS(rBalanceErrorKWh) < 0.02;

END_IF;
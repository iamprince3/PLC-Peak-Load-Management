PROGRAM PRG_Diagnostics
VAR
    xAckPB : BOOL;

    fbAck : R_TRIG;
    fbNewAlarm : R_TRIG;

    xConfigFault : BOOL;
    xCapacityAlarm : BOOL;
    xDemandAlarm : BOOL;
    xMeterAlarm : BOOL;
    xBalanceAlarm : BOOL;
    xIncompleteAlarm : BOOL;

    xAnyAlarm : BOOL;
    xAlarmLatched : BOOL;

    nAlarmEpisodes : DINT;
    iAlarmCode : INT;

    xReady : BOOL;
    xRunning : BOOL;
    xPaused : BOOL;
END_VAR

// 01. Configuration monitoring
xConfigFault := PRG_Experiment.xConfigError;


// 02. Capacity monitoring
xCapacityAlarm :=
    PRG_Experiment.Priority.xInfeasible OR
    PRG_Experiment.Adaptive.xInfeasible;


// 03. Demand violation monitoring
xDemandAlarm :=
    PRG_Experiment.Priority.xOverLimit OR
    PRG_Experiment.Adaptive.xOverLimit;


// 04. Independent meter fault detection
xMeterAlarm := PLC_PRG.xMeterFault;


// 05. Energy balance monitoring
xBalanceAlarm :=
    (PRG_Experiment.nMinute > 0) AND
    NOT PRG_Experiment.xAllBalancesOK;


// 06. Incomplete workload detection
xIncompleteAlarm :=
    PRG_Experiment.xFinished AND
    (
        (PRG_Experiment.Priority.nPendingTotal > 0)
        OR
        (PRG_Experiment.Adaptive.nPendingTotal > 0)
    );


// 07. Master alarm
xAnyAlarm :=
    xConfigFault OR
    xCapacityAlarm OR
    xDemandAlarm OR
    xMeterAlarm OR
    xBalanceAlarm OR
    xIncompleteAlarm;


// 08. Alarm episode counter
fbNewAlarm(CLK := xAnyAlarm);

IF fbNewAlarm.Q THEN
    nAlarmEpisodes := nAlarmEpisodes + 1;
END_IF;


// 09. Alarm acknowledgement
fbAck(CLK := xAckPB);

IF xAnyAlarm THEN
    xAlarmLatched := TRUE;
ELSIF fbAck.Q THEN
    xAlarmLatched := FALSE;
END_IF;


// 10. Alarm classification
iAlarmCode := 0;

IF xConfigFault THEN
    iAlarmCode := 10;

ELSIF xCapacityAlarm THEN
    iAlarmCode := 20;

ELSIF xDemandAlarm THEN
    iAlarmCode := 30;

ELSIF xMeterAlarm THEN
    iAlarmCode := 40;

ELSIF xBalanceAlarm THEN
    iAlarmCode := 50;

ELSIF xIncompleteAlarm THEN
    iAlarmCode := 60;

END_IF;


// 11. Operating status
xReady :=
    NOT PRG_Experiment.xConfigError AND
    NOT PRG_Experiment.xRun AND
    (PRG_Experiment.nMinute = 0);

xRunning :=
    PRG_Experiment.xRun AND
    NOT PRG_Experiment.xFinished;

xPaused :=
    NOT PRG_Experiment.xRun AND
    NOT PRG_Experiment.xFinished AND
    (PRG_Experiment.nMinute > 0);
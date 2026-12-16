FUNCTION_BLOCK FB_AnalogMeter

VAR_INPUT
    iRaw : INT;
    rRatedKW : REAL;
END_VAR

VAR_OUTPUT
    rMeasuredKW : REAL;
    xValid : BOOL;
END_VAR

xValid := (iRaw >= 0)
          AND (iRaw <= 10000)
          AND (rRatedKW > 0.0);

IF xValid THEN

    rMeasuredKW :=
        (INT_TO_REAL(iRaw) / 10000.0)
        * rRatedKW;

ELSE

    rMeasuredKW := -1.0;

END_IF;
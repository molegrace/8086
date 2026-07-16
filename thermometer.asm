; Assumptions:
; - ADC data lines are connected to 8255 Port A.
; - Temperature output display is connected to Port B.
; - ADC control/status lines use Port C:
;   PC0 = RD, PC1 = WR, PC2 = INTR.

.MODEL SMALL
.STACK 100H

; 8255 port addresses
; Port A receives the digital result from the ADC.
; Port B forwards the measured temperature to the output device.
; Port C handles ADC control and status signals.
PORT_A EQU 00H
PORT_B EQU 02H
PORT_C EQU 04H
CTRL   EQU 06H

; 8255 control word: Port A input, Port B output, Port C used for control.
PPI_CONFIG EQU 91H

; Port C control states for the ADC interface.
; WR starts conversion, RD reads the finished sample, and INTR signals completion.
ADC_START_CONVERSION EQU 00000010B
ADC_IDLE             EQU 00000011B
ADC_ENABLE_READ      EQU 00000001B
ADC_INTR_BIT         EQU 00000100B

.CODE
MAIN PROC
    ; No data variables are used, but DS is still initialized for correctness.
    MOV AX, @DATA
    MOV DS, AX

    ; Program the 8255 so each port matches the connected hardware direction.
    MOV DX, CTRL
    MOV AL, PPI_CONFIG
    OUT DX, AL

READ_TEMPERATURE_FOREVER:
    ; Pulse WR to begin a new ADC conversion.
    ; This tells the ADC to sample the analog temperature input.
    MOV DX, PORT_C
    MOV AL, ADC_START_CONVERSION
    OUT DX, AL
    CALL SHORT_DELAY

    ; Return the control lines to their inactive state after the start pulse.
    MOV AL, ADC_IDLE
    OUT DX, AL

WAIT_UNTIL_CONVERSION_FINISHES:
    ; Read Port C repeatedly while the ADC is working.
    MOV DX, PORT_C
    IN AL, DX

    ; INTR stays high while conversion is busy and goes low when ready.
    TEST AL, ADC_INTR_BIT
    JNZ WAIT_UNTIL_CONVERSION_FINISHES

    ; Pull RD low so the ADC can place its digital value on Port A.
    MOV AL, ADC_ENABLE_READ
    OUT DX, AL

    ; Read the converted temperature byte from the ADC output lines.
    MOV DX, PORT_A
    IN AL, DX

    ; Keep a copy in BL before Port C is used again.
    MOV BL, AL

    ; Return RD high after the sample has been captured.
    MOV DX, PORT_C
    MOV AL, ADC_IDLE
    OUT DX, AL

    ; Send the temperature byte to the display/output hardware on Port B.
    MOV DX, PORT_B
    MOV AL, BL
    OUT DX, AL

    ; Wait briefly before taking the next reading.
    CALL LONG_DELAY
    JMP READ_TEMPERATURE_FOREVER
MAIN ENDP

SHORT_DELAY PROC
    ; Save CX because LOOP modifies it.
    PUSH CX

    ; Small delay used to make the WR start pulse detectable.
    MOV CX, 100

SHORT_WAIT:
    LOOP SHORT_WAIT

    POP CX
    RET
SHORT_DELAY ENDP

LONG_DELAY PROC
    ; Save registers used for the nested countdown loops.
    PUSH BX
    PUSH CX

    ; BX counts the number of full inner-loop passes.
    MOV BX, 20

LONG_WAIT_PASS:
    ; CX creates one long countdown pass.
    MOV CX, 0FFFFH

LONG_WAIT_TICK:
    LOOP LONG_WAIT_TICK

    ; Repeat the long pass several times to slow down updates.
    DEC BX
    JNZ LONG_WAIT_PASS

    POP CX
    POP BX
    RET
LONG_DELAY ENDP

END MAIN

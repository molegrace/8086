; Assumptions:
; - ADC data lines are connected to 8255 Port A.
; - Temperature output display is connected to Port B.
; - ADC control/status lines use Port C:
;   PC0 = RD, PC1 = WR, PC2 = INTR.

.MODEL SMALL
.STACK 100H

; 8255 port addresses
PORT_A EQU 00H
PORT_B EQU 02H
PORT_C EQU 04H
CTRL   EQU 06H

; 8255 control word: Port A input, Port B output, Port C used for control.
PPI_CONFIG EQU 91H

; Port C control states for the ADC interface.
ADC_START_CONVERSION EQU 00000010B
ADC_IDLE             EQU 00000011B
ADC_ENABLE_READ      EQU 00000001B
ADC_INTR_BIT         EQU 00000100B

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    MOV DX, CTRL
    MOV AL, PPI_CONFIG
    OUT DX, AL

READ_TEMPERATURE_FOREVER:
    ; Pulse WR to begin a new ADC conversion.
    MOV DX, PORT_C
    MOV AL, ADC_START_CONVERSION
    OUT DX, AL
    CALL SHORT_DELAY

    MOV AL, ADC_IDLE
    OUT DX, AL

WAIT_UNTIL_CONVERSION_FINISHES:
    ; INTR stays high while conversion is busy and goes low when ready.
    MOV DX, PORT_C
    IN AL, DX
    TEST AL, ADC_INTR_BIT
    JNZ WAIT_UNTIL_CONVERSION_FINISHES

    ; Pull RD low so the ADC can place its digital value on Port A.
    MOV AL, ADC_ENABLE_READ
    OUT DX, AL

    MOV DX, PORT_A
    IN AL, DX
    MOV BL, AL

    ; Return RD high after the sample has been captured.
    MOV DX, PORT_C
    MOV AL, ADC_IDLE
    OUT DX, AL

    MOV DX, PORT_B
    MOV AL, BL
    OUT DX, AL

    CALL LONG_DELAY
    JMP READ_TEMPERATURE_FOREVER
MAIN ENDP

SHORT_DELAY PROC
    PUSH CX

    MOV CX, 100

SHORT_WAIT:
    LOOP SHORT_WAIT

    POP CX
    RET
SHORT_DELAY ENDP

LONG_DELAY PROC
    PUSH BX
    PUSH CX

    MOV BX, 20

LONG_WAIT_PASS:
    MOV CX, 0FFFFH

LONG_WAIT_TICK:
    LOOP LONG_WAIT_TICK

    DEC BX
    JNZ LONG_WAIT_PASS

    POP CX
    POP BX
    RET
LONG_DELAY ENDP

END MAIN

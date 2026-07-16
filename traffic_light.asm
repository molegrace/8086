; Port A bit mapping:
; PA0 = Road 1 red
; PA1 = Road 1 yellow
; PA2 = Road 1 green
; PA3 = Road 2 red
; PA4 = Road 2 yellow
; PA5 = Road 2 green

.MODEL SMALL
.STACK 100H

; 8255 port addresses
; Port A drives all traffic light lamps.
; CTRL configures the 8255 operating mode.
PORT_A EQU 00H
CTRL   EQU 06H

; Light output patterns
; Each constant describes the full lamp state for both roads at once.
ROAD1_GREEN_ROAD2_RED    EQU 00001100B
ROAD1_YELLOW_ROAD2_RED   EQU 00001010B
BOTH_ROADS_RED           EQU 00001001B
ROAD1_RED_ROAD2_GREEN    EQU 00100001B
ROAD1_RED_ROAD2_YELLOW   EQU 00010001B

.CODE
MAIN PROC
    ; Initialize DS even though this program mainly uses constants.
    MOV AX, @DATA
    MOV DS, AX

    ; Mode 0, all 8255 ports configured as output.
    ; Every traffic lamp is controlled by output bits from the processor.
    MOV DX, CTRL
    MOV AL, 80H
    OUT DX, AL

RUN_SIGNAL_SEQUENCE:
    ; Select Port A because that is where all lamp control bits are wired.
    MOV DX, PORT_A

    ; Allow Road 1 traffic to move while Road 2 remains stopped.
    MOV AL, ROAD1_GREEN_ROAD2_RED
    OUT DX, AL
    CALL LONG_DELAY

    ; Warn Road 1 that its green phase is about to end.
    MOV AL, ROAD1_YELLOW_ROAD2_RED
    OUT DX, AL
    CALL SHORT_DELAY

    ; Brief all-red phase for safer transition between directions.
    MOV AL, BOTH_ROADS_RED
    OUT DX, AL
    CALL SHORT_DELAY

    ; Now allow Road 2 traffic to move while Road 1 stops.
    MOV AL, ROAD1_RED_ROAD2_GREEN
    OUT DX, AL
    CALL LONG_DELAY

    ; Warn Road 2 that its green phase is about to end.
    MOV AL, ROAD1_RED_ROAD2_YELLOW
    OUT DX, AL
    CALL SHORT_DELAY

    ; Another all-red pause before the cycle repeats.
    MOV AL, BOTH_ROADS_RED
    OUT DX, AL
    CALL SHORT_DELAY

    ; Repeat forever to keep the junction operating continuously.
    JMP RUN_SIGNAL_SEQUENCE
MAIN ENDP

SHORT_DELAY PROC
    ; Save registers used by the delay loops.
    PUSH BX
    PUSH CX

    ; Short delay for yellow and transition phases.
    MOV BX, 10

SHORT_WAIT_PASS:
    MOV CX, 0FFFFH

SHORT_WAIT_TICK:
    LOOP SHORT_WAIT_TICK

    DEC BX
    JNZ SHORT_WAIT_PASS

    POP CX
    POP BX
    RET
SHORT_DELAY ENDP

LONG_DELAY PROC
    ; Save registers used by the delay loops.
    PUSH BX
    PUSH CX

    ; Longer delay for the green phases.
    MOV BX, 50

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

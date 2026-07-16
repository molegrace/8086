.MODEL SMALL
.STACK 100H

; 8255 port addresses
; PORT_A carries the coil activation pattern to the motor driver.
; CTRL selects the operating mode of the 8255 interface chip.
PORT_A EQU 00H
CTRL   EQU 06H

.DATA
; Full-step sequence for a 4-phase stepper motor.
; Each value energizes a different pair of coils.
; Repeating this table in order keeps the motor spinning continuously.
STEP_SEQUENCE DB 09H, 0CH, 06H, 03H

.CODE
MAIN PROC
    ; Load the program data segment so STEP_SEQUENCE can be accessed.
    MOV AX, @DATA
    MOV DS, AX

    ; Mode 0, all 8255 ports configured as output.
    ; The motor driver only needs output signals from the processor.
    MOV DX, CTRL
    MOV AL, 80H
    OUT DX, AL

ROTATE_CONTINUOUSLY:
    ; Start from the first entry in the stepping table.
    LEA SI, STEP_SEQUENCE

    ; CX counts how many step patterns remain in this cycle.
    MOV CX, LENGTHOF STEP_SEQUENCE

OUTPUT_NEXT_STEP:
    ; Read the next coil pattern from memory.
    MOV AL, [SI]

    ; Send that pattern to Port A to energize the matching coils.
    MOV DX, PORT_A
    OUT DX, AL

    ; Wait long enough for the motor to physically move one step.
    CALL STEP_DELAY

    ; Advance to the next step pattern in the sequence.
    INC SI

    ; Repeat until all patterns in the table have been used once.
    LOOP OUTPUT_NEXT_STEP

    ; Start over so the motor keeps rotating forever.
    JMP ROTATE_CONTINUOUSLY
MAIN ENDP

STEP_DELAY PROC
    ; Save registers used by the delay routine.
    PUSH BX
    PUSH CX

    ; BX controls how many large delay passes will be executed.
    MOV BX, 20

DELAY_PASS:
    ; CX creates one long countdown pass.
    MOV CX, 0FFFFH

WAIT_FOR_COUNTER:
    ; LOOP decrements CX until it reaches zero.
    LOOP WAIT_FOR_COUNTER

    ; Repeat the long countdown BX times for a visible delay.
    DEC BX
    JNZ DELAY_PASS

    ; Restore registers before returning to the main program.
    POP CX
    POP BX
    RET
STEP_DELAY ENDP

END MAIN

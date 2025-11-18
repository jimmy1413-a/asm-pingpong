; =========================================================
; PONG RETRO v2.1 - MASM/DOSBox
; Línea central 100% CENTRADA + Marcadores con ":", TODO CORREGIDO
; =========================================================

.MODEL SMALL
.STACK 100H

.DATA
    ; Variables del juego
    ball_x DB 40
    ball_y DB 12
    ball_dx DB 1
    ball_dy DB 1
    
    paddle1_y DB 10
    paddle2_y DB 10
    paddle_height DB 4

    score1 DB 0
    score2 DB 0
    game_over DB 0
    game_mode DB 0
    
    ; Mensajes CON DOS PUNTOS Y ESPACIO:
    player1_msg DB 'JUGADOR 1: ', '$'   ; ← FORMATO "JUGADOR 1: "
    player2_msg DB 'JUGADOR 2: ', '$'   ; ← FORMATO "JUGADOR 2: "
    ia_msg DB 'I.A. DIFICIL: ', '$'     ; ← FORMATO "I.A. DIFICIL: "
    vs_msg DB '    V S    ', '$'
    game_over_msg DB 'G A M E   O V E R', '$'
    winner_msg DB 'GANADOR: ', '$'
    play_again_msg DB 'JUGAR OTRA? (S/N): ', '$'
    press_key_msg DB 'Usa 1, 2 o 3 para seleccionar', '$'
    
    ; ===== MENÚ PRINCIPAL (40 chars EXACTOS) =====
    menu_top DB '+--------------------------------------+', '$'
    menu_title DB '|           PONG RETRO v2.1            |', '$'
    menu_line DB '|  ----------------------------------  |', '$'
    menu_option1 DB '|   1 o DOS JUGADORES                  |', '$'
    menu_option2 DB '|   2 o VS IA (DIFICIL)                |', '$'
    menu_option3 DB '|   3 o SALIR                          |', '$'
    menu_empty DB '|                                      |', '$'
    menu_bot DB '+--------------------------------------+', '$'
    
    ; ===== GAME OVER FRAME (40 chars) =====
    go_top DB '+--------------------------------------+', '$'
    go_empty DB '|                                      |', '$'
    go_bot DB '+--------------------------------------+', '$'
    
    ; ===== CONSTANTES DE POSICIÓN =====
    MENU_X EQU 20      ; (80-40)/2 = 20
    MENU_Y EQU 7       ; Centrado vertical
    
    GO_X EQU 20
    GO_Y EQU 6
    
    VS_X EQU 35        ; Para centrar VS entre marcadores
    
    CENTER_LINE EQU 40 ; ← CENTRO EXACTO: 80 columnas / 2

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX
    
    CALL MAIN_MENU
    
    MOV AH, 4CH
    INT 21H
MAIN ENDP

; ---------------------------------------------------------
; MACRO: Dibujar línea en posición exacta
; ---------------------------------------------------------
DRAW_LINE MACRO row, col, offset_str
    MOV AH, 02H
    MOV BH, 0
    MOV DH, row
    MOV DL, col
    INT 10H
    
    LEA DX, offset_str
    MOV AH, 09H
    INT 21H
ENDM

; =========================================================
; MENÚ PRINCIPAL
; =========================================================
MAIN_MENU PROC
menu_start:
    CALL CLEAR_SCREEN
    
    ; Fondo azul oscuro con letras amarillo brillante
    MOV AH, 06H
    MOV AL, 0
    MOV BH, 1EH
    MOV CX, 0
    MOV DX, 184FH
    INT 10H
    
    ; Dibujar marco COMPLETO (9 líneas)
    DRAW_LINE MENU_Y,   MENU_X, OFFSET menu_top
    DRAW_LINE MENU_Y+1, MENU_X, OFFSET menu_title
    DRAW_LINE MENU_Y+2, MENU_X, OFFSET menu_line
    DRAW_LINE MENU_Y+3, MENU_X, OFFSET menu_empty
    DRAW_LINE MENU_Y+4, MENU_X, OFFSET menu_option1
    DRAW_LINE MENU_Y+5, MENU_X, OFFSET menu_option2
    DRAW_LINE MENU_Y+6, MENU_X, OFFSET menu_option3
    DRAW_LINE MENU_Y+7, MENU_X, OFFSET menu_empty
    DRAW_LINE MENU_Y+8, MENU_X, OFFSET menu_bot
    
    ; Mensaje de ayuda CENTRADO
    DRAW_LINE MENU_Y+10, MENU_X+6, OFFSET press_key_msg
    
    ; Esperar tecla
    MOV AH, 00H
    INT 16H
    
    CMP AL, '1'
    JE two_players
    CMP AL, '2'
    JE vs_ia
    CMP AL, '3'
    JE exit_menu
    
    JMP menu_start

two_players:
    MOV game_mode, 0
    CALL START_GAME
    JMP menu_start

vs_ia:
    MOV game_mode, 1
    CALL START_GAME
    JMP menu_start

exit_menu:
    RET
MAIN_MENU ENDP

; =========================================================
; START_GAME - Inicia/Reinicia partida
; =========================================================
START_GAME PROC
    MOV game_over, 0

init_game:
    MOV ball_x, 40
    MOV ball_y, 12
    MOV ball_dx, 1
    MOV ball_dy, 1
    MOV paddle1_y, 10
    MOV paddle2_y, 10
    MOV score1, 0
    MOV score2, 0

game_loop:
    CALL CLEAR_SCREEN
    CALL DRAW_BORDERS
    CALL DRAW_SCORES
    CALL DRAW_PADDLES
    CALL DRAW_BALL
    
    CALL CHECK_INPUT
    
    MOV AL, game_mode
    CMP AL, 1
    JNE no_ia
    CALL MOVE_IA
no_ia:
    
    CALL UPDATE_BALL
    CALL CHECK_COLLISIONS
    
    CALL CHECK_WINNER
    CMP game_over, 1
    JE game_finished
    
    CALL DELAY
    
    JMP game_loop

game_finished:
    CALL SHOW_GAME_OVER
    MOV AL, game_over
    CMP AL, 0
    JE init_game
    CMP AL, 2
    JE finish_to_menu
    
finish_to_menu:
    RET
START_GAME ENDP

; =========================================================
; DIBUJAR ELEMENTOS DEL JUEGO
; =========================================================

DRAW_BORDERS PROC
    ; Línea superior
    MOV CX, 80
    MOV DH, 0
    MOV DL, 0
draw_top:
    MOV AH, 02H
    MOV BH, 0
    INT 10H
    MOV AH, 02H
    MOV DL, '-'
    INT 21H
    INC DL
    LOOP draw_top
    
    ; Línea inferior
    MOV CX, 80
    MOV DH, 24
    MOV DL, 0
draw_bottom:
    MOV AH, 02H
    MOV BH, 0
    INT 10H
    MOV AH, 02H
    MOV DL, '-'
    INT 21H
    INC DL
    LOOP draw_bottom
    
    ; =========================================================
    ; LÍNEA CENTRAL 100% CENTRADA - CORREGIDA DEFINITIVAMENTE
    ; =========================================================
    MOV DH, 1
    MOV CX, 23
draw_center:
    ; RESTAURAR DL en CADA ITERACIÓN para evitar desplazamiento
    MOV DL, CENTER_LINE    ; ← COLUMNA 40 EXACTA SIEMPRE
    MOV AH, 02H
    MOV BH, 0
    INT 10H
    
    ; Patrón punteado: | en filas impares, espacio en pares
    TEST DH, 1
    JZ skip_dot
    MOV AH, 02H
    MOV DL, '|'
    INT 21H
    JMP next_center
skip_dot:
    MOV AH, 02H
    MOV DL, ' '
    INT 21H
next_center:
    INC DH
    LOOP draw_center
    
    RET
DRAW_BORDERS ENDP

DRAW_SCORES PROC
    ; JUGADOR 1 (IZQUIERDA) - CON ": "
    MOV AH, 02H
    MOV BH, 0
    MOV DH, 0
    MOV DL, 5
    INT 10H
    LEA DX, player1_msg
    MOV AH, 09H
    INT 21H
    MOV DL, score1
    ADD DL, '0'
    MOV AH, 02H
    INT 21H
    
    ; VS CENTRADO
    MOV AH, 02H
    MOV DH, 0
    MOV DL, VS_X
    INT 10H
    LEA DX, vs_msg
    MOV AH, 09H
    INT 21H
    
    ; JUGADOR 2/IA (DERECHA) - CON ": "
    MOV AH, 02H
    MOV DH, 0
    MOV DL, 65    ; Posición ajustada para texto largo
    INT 10H
    
    MOV AL, game_mode
    CMP AL, 1
    JE show_ia
    
    LEA DX, player2_msg
    JMP show_score2

show_ia:
    LEA DX, ia_msg

show_score2:
    MOV AH, 09H
    INT 21H
    MOV DL, score2
    ADD DL, '0'
    MOV AH, 02H
    INT 21H
    
    RET
DRAW_SCORES ENDP

; =========================================================
; PALETAS ESTILO CLÁSICO - LÍNEA VERTICAL DELGADA
; =========================================================
DRAW_PADDLES PROC
    ; Paleta izquierda (X=2)
    MOV CL, paddle_height
    MOV DL, paddle1_y
draw_paddle1:
    MOV AH, 02H
    MOV DH, DL
    MOV DL, 2
    MOV BH, 0
    INT 10H
    MOV AH, 02H
    MOV DL, 179    ; │ - LÍNEA VERTICAL DELGADA
    INT 21H
    INC DH
    MOV DL, DH
    LOOP draw_paddle1
    
    ; Paleta derecha (X=77)
    MOV CL, paddle_height
    MOV DL, paddle2_y
draw_paddle2:
    MOV AH, 02H
    MOV DH, DL
    MOV DL, 77
    MOV BH, 0
    INT 10H
    MOV AH, 02H
    MOV DL, 179    ; │ - LÍNEA VERTICAL DELGADA
    INT 21H
    INC DH
    MOV DL, DH
    LOOP draw_paddle2
    
    RET
DRAW_PADDLES ENDP

DRAW_BALL PROC
    MOV AH, 02H
    MOV BH, 0
    MOV DH, ball_y
    MOV DL, ball_x
    INT 10H
    
    MOV AH, 02H
    MOV DL, 'o'
    INT 21H
    RET
DRAW_BALL ENDP

; =========================================================
; LÓGICA DEL JUEGO
; =========================================================

CHECK_INPUT PROC
    MOV AH, 01H
    INT 16H
    JZ no_input
    
    MOV AH, 00H
    INT 16H
    
    CMP AL, 0
    JE extended_key
    
    ; Jugador 1 (W/S)
    CMP AL, 'w'
    JE p1_up
    CMP AL, 'W'
    JE p1_up
    CMP AL, 's'
    JE p1_down
    CMP AL, 'S'
    JE p1_down
    
    JMP no_input

extended_key:
    CMP AH, 48H    ; Flecha arriba
    JE p2_up
    CMP AH, 50H    ; Flecha abajo
    JE p2_down
    JMP no_input

p1_up:
    CMP paddle1_y, 1
    JLE no_input
    DEC paddle1_y
    JMP no_input

p1_down:
    MOV AL, paddle1_y
    ADD AL, paddle_height
    CMP AL, 24
    JGE no_input
    INC paddle1_y
    JMP no_input

p2_up:
    MOV AL, game_mode
    CMP AL, 0
    JNE no_input
    
    CMP paddle2_y, 1
    JLE no_input
    DEC paddle2_y
    JMP no_input

p2_down:
    MOV AL, game_mode
    CMP AL, 0
    JNE no_input
    
    MOV AL, paddle2_y
    ADD AL, paddle_height
    CMP AL, 24
    JGE no_input
    INC paddle2_y

no_input:
    RET
CHECK_INPUT ENDP

MOVE_IA PROC
    PUSH AX
    
    MOV AL, ball_y
    MOV BL, paddle2_y
    ADD BL, paddle_height
    SHR BL, 1
    
    SUB BL, 2
    CMP AL, BL
    JL ia_up
    
    MOV BL, paddle2_y
    ADD BL, paddle_height
    SHR BL, 1
    ADD BL, 2
    CMP AL, BL
    JG ia_down
    
    JMP ia_done

ia_up:
    CMP paddle2_y, 1
    JLE ia_done
    DEC paddle2_y
    JMP ia_done

ia_down:
    MOV AL, paddle2_y
    ADD AL, paddle_height
    CMP AL, 24
    JGE ia_done
    INC paddle2_y

ia_done:
    POP AX
    RET
MOVE_IA ENDP

UPDATE_BALL PROC
    MOV AL, ball_dx
    ADD ball_x, AL
    
    MOV AL, ball_dy
    ADD ball_y, AL
    RET
UPDATE_BALL ENDP

CHECK_COLLISIONS PROC
    CMP ball_y, 1
    JLE bounce_y
    CMP ball_y, 23
    JGE bounce_y
    
    CMP ball_x, 3
    JNE check_right_paddle
    
    MOV AL, ball_y
    CMP AL, paddle1_y
    JL check_right_paddle
    MOV AH, paddle1_y
    ADD AH, paddle_height
    DEC AH
    CMP AL, AH
    JG check_right_paddle
    
    NEG ball_dx
    RET

check_right_paddle:
    CMP ball_x, 76
    JNE check_goals
    
    MOV AL, ball_y
    CMP AL, paddle2_y
    JL check_goals
    MOV AH, paddle2_y
    ADD AH, paddle_height
    DEC AH
    CMP AL, AH
    JG check_goals
    
    NEG ball_dx
    RET

check_goals:
    CMP ball_x, 1
    JLE goal_right
    CMP ball_x, 79
    JGE goal_left
    RET

goal_left:
    INC score1
    CALL RESET_BALL
    RET

goal_right:
    INC score2
    CALL RESET_BALL
    RET

bounce_y:
    NEG ball_dy
    RET
CHECK_COLLISIONS ENDP

RESET_BALL PROC
    MOV ball_x, 40
    MOV ball_y, 12
    NEG ball_dx
    
    MOV AH, 00H
    INT 1AH
    TEST DL, 1
    JZ keep_dy
    NEG ball_dy
keep_dy:
    RET
RESET_BALL ENDP

CHECK_WINNER PROC
    CMP score1, 5
    JE set_winner
    CMP score2, 5
    JE set_winner
    RET

set_winner:
    MOV game_over, 1
    RET
CHECK_WINNER ENDP

; =========================================================
; SHOW_GAME_OVER - TODO 100% CENTRADO
; =========================================================
SHOW_GAME_OVER PROC
    CALL CLEAR_SCREEN
    
    ; Fondo rojo oscuro con letras blancas brillantes
    MOV AH, 06H
    MOV AL, 0
    MOV BH, 4FH
    MOV CX, 0
    MOV DX, 184FH
    INT 10H
    
    ; Dibujar marco Game Over
    DRAW_LINE GO_Y,   GO_X, OFFSET go_top
    DRAW_LINE GO_Y+1, GO_X, OFFSET go_empty
    
    ; =============== GAME OVER CENTRADO PERFECTO ================
    ; "G A M E   O V E R" = 17 chars → (40-17)/2 = 11.5 → 11
    DRAW_LINE GO_Y+2, GO_X+11, OFFSET game_over_msg
    
    DRAW_LINE GO_Y+3, GO_X, OFFSET go_empty
    
    ; =============== MENSAJE DE GANADOR CENTRADO ================
    CMP score1, 5
    JE player1_wins_cent
    
    MOV AL, game_mode
    CMP AL, 1
    JE ia_wins_cent
    JMP player2_wins_cent

player1_wins_cent:
    ; "GANADOR: JUGADOR 1" = 19 chars → (40-19)/2 = 10.5 → 10
    DRAW_LINE GO_Y+4, GO_X+10, OFFSET winner_msg
    MOV AH, 02H
    MOV DH, GO_Y+4
    MOV DL, GO_X+19  ; 10 + 9 = 19
    INT 10H
    LEA DX, player1_msg
    MOV AH, 09H
    INT 21H
    JMP show_play_prompt

player2_wins_cent:
    ; "GANADOR: JUGADOR 2" = 19 chars → pos 10
    DRAW_LINE GO_Y+4, GO_X+10, OFFSET winner_msg
    MOV AH, 02H
    MOV DH, GO_Y+4
    MOV DL, GO_X+19
    INT 10H
    LEA DX, player2_msg
    MOV AH, 09H
    INT 21H
    JMP show_play_prompt

ia_wins_cent:
    ; "GANADOR: I.A. DIFICIL" = 23 chars → (40-23)/2 = 8.5 → 8
    DRAW_LINE GO_Y+4, GO_X+8, OFFSET winner_msg
    MOV AH, 02H
    MOV DH, GO_Y+4
    MOV DL, GO_X+18  ; 8 + 9 + 1 = 18
    INT 10H
    LEA DX, ia_msg
    MOV AH, 09H
    INT 21H
    JMP show_play_prompt

show_play_prompt:
    ; =============== PREGUNTA CENTRADA ================
    ; "JUGAR OTRA? (S/N): " = 20 chars → (40-20)/2 = 10
    DRAW_LINE GO_Y+6, GO_X, OFFSET go_empty
    DRAW_LINE GO_Y+7, GO_X+10, OFFSET play_again_msg
    DRAW_LINE GO_Y+8, GO_X, OFFSET go_bot
    
    ; Esperar respuesta
    MOV AH, 00H
    INT 16H
    
    CMP AL, 'S'
    JE yes_play
    CMP AL, 's'
    JE yes_play
    
    JMP no_play

yes_play:
    MOV score1, 0
    MOV score2, 0
    MOV game_over, 0
    RET

no_play:
    MOV game_over, 2
    RET
SHOW_GAME_OVER ENDP

CLEAR_SCREEN PROC
    MOV AH, 00H
    MOV AL, 03H
    INT 10H
    RET
CLEAR_SCREEN ENDP

DELAY PROC
    MOV CX, 3
delay_outer:
    PUSH CX
    MOV CX, 0FFFFH
delay_inner:
    NOP
    LOOP delay_inner
    POP CX
    LOOP delay_outer
    RET
DELAY ENDP

END MAIN
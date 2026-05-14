data segment
    matrix db '5','7','1','2',\
              '1','3','2','h',\
              'a','9','4','2',\
              '3','e','2','7',\
              '5','0','6','6',\
              '0','b','2','p',\
              'x','8','7','1'
    cleaned_matrix db 28 dup (?)
    sum_vect db 7 dup (0)
    col_sum_vect db 4 dup (0)
    old_1Ch dw ?, ?
    counter dw 0
    current_task db 1
    lesson1_count db 0
    lesson2_count db 0
    process_finalized db 0
    date_time_str db 32 dup (' '), '$'  ; "Monday, April 09, 2026 00:00:00" = 31 chars + '$'
    day_names db "Sunday   ","Monday   ","Tuesday  ","Wednesday","Thursday ","Friday   ","Saturday "
    month_names db "January  ","February ","March    ","April    ","May      ","June     ","July     ","August   ","September","October  ","November ","December "
    preprocessing_title db "MATRIX PREPROCESSING", '$'
    processing_title db "MATRIX PROCESSING", '$'
    task1_msg db "__________________Matrix__________________", 10, 13, '$'
    task2_msg db "__________Step 1: Matrix Data Cleaning________", 10, 13, '$'
    task3_msg db "________Step 2: Matrix Data Normalization______", 10, 13, '$'
    task4_msg db "________Step 3: Matrix Reduction on Rows______", 10, 13, '$'
    task5_msg db "__Step 4: Matrix Reduction on Rows and Columns_", 10, 13, '$'
    task6_msg db "_______Horizontal Reflexion of the Matrix_____", 10, 13, '$'
    task7_msg db "_______Vertical Reflexion of the Matrix_____", 10, 13, '$'
    newline db 10, 13, '$'
    space db ' ', '$'
    center_space db '                                    ', '$'  ; 36 spaces for matrix
    center_space_msg db '                 ', '$'  ; 17 spaces for task messages
    red_color db 27, '[31m', '$'
    green_color db 27, '[32m', '$'
    yellow_color db 27, '[33m', '$'
    blue_color db 27, '[34m', '$'
    white_color db 27, '[37m', '$'
    reset_color db 27, '[0m', '$'
    exit_msg db "Process end?. Press any button to quit", 10, 13, '$'
    esc_msg db "Press ESC to quit", 10, 13, '$'
data ends

mapile segment stack
    dw 128 dup (?)
    tos label word
mapile ends

code segment
    assume cs:code, ds:data, ss:mapile

start:
    mov ax, data
    mov ds, ax
    mov ax, mapile
    mov ss, ax
    mov sp, offset tos

    mov ax, 351Ch
    int 21h
    mov word ptr old_1Ch, bx
    mov word ptr old_1Ch+2, es

    mov ax, 251Ch
    push ds
    push cs
    pop ds
    mov dx, offset new_1Ch
    int 21h
    pop ds

    mov current_task, 1
    
    mov ax, 0003h
    int 10h
    
wait_loop:
    cmp process_finalized, 1
    je program_end

    mov ah, 01h
    int 16h
    jz wait_loop
    
    mov ah, 00h
    int 16h
    
    cmp al, 27
    je program_end
    
    jmp wait_loop

program_end:
    mov ax, 0003h
    int 10h
    mov ah, 09h
    mov dx, offset center_space_msg
    int 21h
    mov dx, offset yellow_color
    int 21h
    mov dx, offset exit_msg
    int 21h
    mov dx, offset reset_color
    int 21h

    mov ax, 251Ch
    push ds
    mov dx, word ptr old_1Ch
    mov ds, word ptr old_1Ch+2
    int 21h
    pop ds

clear_keyboard_buffer:
    mov ah, 01h
    int 16h
    jz wait_for_key
    mov ah, 00h
    int 16h
    jmp clear_keyboard_buffer

wait_for_key:
    mov ah, 00h
    int 16h

    mov ax, 4C00h
    int 21h

new_1Ch proc far
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push ds
    push es
    
    mov ax, data
    mov ds, ax
    
    inc counter
    cmp counter, 546
    jae continue_interrupt
    jmp exit_interrupt

continue_interrupt:
    mov counter, 0
    
    mov ax, 0003h
    int 10h
    
    mov al, current_task
    
    cmp al, 1
    je exec_task1
    cmp al, 2
    je exec_task2
    cmp al, 3
    je exec_task3
    cmp al, 4
    je exec_task4
    cmp al, 5
    je exec_task5
    cmp al, 6
    je exec_task6
    cmp al, 7
    je exec_task7
    jmp next_task
    
exec_task1:
    call TASK1
    jmp next_task
    
exec_task2:
    call TASK2
    jmp next_task
    
exec_task3:
    call TASK3
    jmp next_task
    
exec_task4:
    call TASK4
    jmp next_task
    
exec_task5:
    call TASK5
    jmp next_task
    
exec_task6:
    call CLEAN_MATRIX
    call NORMALIZE_MATRIX
    call TASK6
    jmp next_task
    
exec_task7:
    call TASK7
    jmp next_task
    
next_task:
    inc current_task
    
    cmp current_task, 6
    jne check_lesson2
    
    inc lesson1_count
    cmp lesson1_count, 2
    jb reset_to_task1
    mov current_task, 6
    jmp exit_interrupt
    
reset_to_task1:
    mov current_task, 1
    jmp exit_interrupt
    
check_lesson2:
    cmp current_task, 8
    jne exit_interrupt
    
    inc lesson2_count
    cmp lesson2_count, 3
    jb reset_to_task6
    jmp end_program
    
reset_to_task6:
    mov current_task, 6
    jmp exit_interrupt
    
end_program:
    mov process_finalized, 1
    
exit_interrupt:
    pop es
    pop ds
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    iret
new_1Ch endp

TASK1 proc
    call ADD_SYSTEM_TIME
    call DISPLAY_DATE_TOP
    call DISPLAY_TITLE_CENTER
    mov ah, 02h
    mov bh, 0
    mov dh, 3
    mov dl, 0
    int 10h
    mov ah, 09h
    mov dx, offset center_space_msg
    int 21h
    mov dx, offset task1_msg
    int 21h
    mov dx, offset newline
    int 21h
    call DISPLAY_MATRIX
    mov ah, 09h
    mov dx, offset newline
    int 21h
    ret
TASK1 endp

TASK2 proc
    call ADD_SYSTEM_TIME
    call DISPLAY_DATE_TOP
    call DISPLAY_TITLE_CENTER
    mov ah, 02h
    mov bh, 0
    mov dh, 3
    mov dl, 0
    int 10h
    mov ah, 09h
    mov dx, offset center_space_msg
    int 21h
    mov dx, offset task2_msg
    int 21h
    mov dx, offset newline
    int 21h
    call CLEAN_MATRIX
    call DISPLAY_CLEANED_MATRIX
    mov ah, 09h
    mov dx, offset newline
    int 21h
    ret
TASK2 endp

TASK3 proc
    call ADD_SYSTEM_TIME
    call DISPLAY_DATE_TOP
    call DISPLAY_TITLE_CENTER
    mov ah, 02h
    mov bh, 0
    mov dh, 3
    mov dl, 0
    int 10h
    mov ah, 09h
    mov dx, offset center_space_msg
    int 21h
    mov dx, offset task3_msg
    int 21h
    mov dx, offset newline
    int 21h
    call NORMALIZE_MATRIX
    call DISPLAY_NORMALIZED_MATRIX
    mov ah, 09h
    mov dx, offset newline
    int 21h
    ret
TASK3 endp

TASK4 proc
    call ADD_SYSTEM_TIME
    call DISPLAY_DATE_TOP
    call DISPLAY_TITLE_CENTER
    mov ah, 02h
    mov bh, 0
    mov dh, 3
    mov dl, 0
    int 10h
    mov ah, 09h
    mov dx, offset center_space_msg
    int 21h
    mov dx, offset task4_msg
    int 21h
    mov dx, offset newline
    int 21h
    call CALCULATE_SUM_VECTOR
    call DISPLAY_MATRIX_WITH_ROW_SUMS
    mov ah, 09h
    mov dx, offset newline
    int 21h
    ret
TASK4 endp

TASK5 proc
    call ADD_SYSTEM_TIME
    call DISPLAY_DATE_TOP
    call DISPLAY_TITLE_CENTER
    mov ah, 02h
    mov bh, 0
    mov dh, 3
    mov dl, 0
    int 10h
    mov ah, 09h
    mov dx, offset center_space_msg
    int 21h
    mov dx, offset task5_msg
    int 21h
    mov dx, offset newline
    int 21h
    call CALCULATE_SUM_VECTOR
    call CALCULATE_COL_SUM_VECTOR
    call DISPLAY_MATRIX_COMPACT_WITH_SUMS
    mov ah, 09h
    mov dx, offset newline
    int 21h
    ret
TASK5 endp

TASK6 proc
    call ADD_SYSTEM_TIME
    call DISPLAY_DATE_TOP
    call DISPLAY_TITLE_CENTER
    mov ah, 02h
    mov bh, 0
    mov dh, 3
    mov dl, 0
    int 10h
    mov ah, 09h
    mov dx, offset center_space_msg
    int 21h
    mov dx, offset task6_msg
    int 21h
    mov dx, offset newline
    int 21h
    call HORIZONTAL_REFLECTION
    call DISPLAY_REFLECTED_MATRIX
    mov ah, 09h
    mov dx, offset newline
    int 21h
    ret
TASK6 endp

TASK7 proc
    call ADD_SYSTEM_TIME
    call DISPLAY_DATE_TOP
    call DISPLAY_TITLE_CENTER
    mov ah, 02h
    mov bh, 0
    mov dh, 3
    mov dl, 0
    int 10h
    mov ah, 09h
    mov dx, offset center_space_msg
    int 21h
    mov dx, offset task7_msg
    int 21h
    mov dx, offset newline
    int 21h
    cmp lesson2_count, 2
    jne skip_esc_msg
    mov ah, 02h
    mov bh, 0
    mov dh, 11
    mov dl, 0
    int 10h
    mov ah, 09h
    mov dx, offset center_space_msg
    int 21h
    mov dx, offset esc_msg
    int 21h
    mov dx, offset newline
    int 21h
skip_esc_msg:
    call VERTICAL_REFLECTION
    call DISPLAY_VERTICAL_REFLECTED_MATRIX
    mov ah, 09h
    mov dx, offset newline
    int 21h
    ret
TASK7 endp

DISPLAY_DATE_TOP proc
    push ax
    push bx
    push dx
    mov ah, 02h
    mov bh, 0
    mov dh, 0
    mov dl, 24
    int 10h
    mov ah, 09h
    mov dx, offset date_time_str
    int 21h
    mov ah, 02h
    mov bh, 0
    mov dh, 2
    mov dl, 0
    int 10h
    pop dx
    pop bx
    pop ax
    ret
DISPLAY_DATE_TOP endp

DISPLAY_TITLE_CENTER proc
    push ax
    push bx
    push dx
    mov ah, 02h
    mov bh, 0
    mov dh, 2
    mov dl, 30
    cmp current_task, 6
    jb display_preprocessing
    cmp current_task, 7
    jbe display_processing
display_preprocessing:
    mov dx, offset preprocessing_title
    jmp print_title
display_processing:
    mov dx, offset processing_title
print_title:
    int 10h
    mov ah, 09h
    int 21h
    mov ah, 09h
    mov dx, offset newline
    int 21h
    mov ah, 02h
    mov bh, 0
    mov dh, 3
    mov dl, 0
    int 10h
    pop dx
    pop bx
    pop ax
    ret
DISPLAY_TITLE_CENTER endp



BYTE_TO_STR_PAD proc
    push bx
    xor ah, ah
    mov bl, 10
    div bl
    add al, '0'
    add ah, '0'
    pop bx
    ret
BYTE_TO_STR_PAD endp

WORD_TO_STR proc
    push bx
    push cx
    push dx
    mov bx, 1000
    xor dx, dx
    div bx          ; AX = 2025 / 1000 = 2, DX = 2025 % 1000 = 25
    add al, '0'     ; First digit: '2'
    mov cl, al      ; CL = '2'
    mov ax, dx      ; AX = 25
    mov bx, 100
    xor dx, dx
    div bx          ; AX = 25 / 100 = 0, DX = 25 % 100 = 25
    add al, '0'     ; Second digit: '0'
    mov ch, al      ; CH = '0'
    mov ax, dx      ; AX = 25
    mov bl, 10
    xor ah, ah
    div bl          ; AL = 25 / 10 = 2, AH = 25 % 10 = 5
    add al, '0'     ; Third digit: '2'
    add ah, '0'     ; Fourth digit: '5'
    push ax         ; Save third and fourth digits (AL = '2', AH = '5') on the stack
    mov dl, al      ; DL = '2'
    mov dh, ah      ; DH = '5'
    mov ax, cx      ; AL = '2', AH = '0'
    pop cx          ; Restore third and fourth digits (CL = '2', CH = '5')
    mov dl, cl      ; DL = '2'
    mov dh, ch      ; DH = '5'
    pop cx          ; Pop original DX into CX (we don't need it)
    pop cx          ; Pop original CX
    pop bx
    ret
WORD_TO_STR endp

DISPLAY_MATRIX proc
    push ax
    push bx
    push cx
    push dx
    push si
    mov ah, 02h
    mov bh, 0
    mov dh, 5
    mov dl, 0
    int 10h
    mov si, offset matrix
    mov cx, 7
display_row:
    mov ah, 09h
    mov dx, offset center_space
    int 21h
    mov bx, 4
display_col:
    mov dl, [si]
    cmp dl, '0'
    jb not_digit
    cmp dl, '9'
    ja not_digit
    mov ah, 02h
    int 21h
    jmp char_displayed
not_digit:
    push dx
    mov ah, 09h
    mov dx, offset red_color
    int 21h
    pop dx
    mov ah, 02h
    int 21h
    push dx
    mov ah, 09h
    mov dx, offset reset_color
    int 21h
    pop dx
char_displayed:
    mov ah, 09h
    mov dx, offset space
    int 21h
    inc si
    dec bx
    jnz display_col
    mov ah, 09h
    mov dx, offset newline
    int 21h
    dec cx
    jnz display_row
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
DISPLAY_MATRIX endp

ADD_SYSTEM_TIME proc
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    
    ; Clear date_time_str
    mov si, offset date_time_str
    mov cx, 31
clear_date_time:
    mov byte ptr [si], ' '
    inc si
    loop clear_date_time
    mov si, offset date_time_str
    
    ; Get system date
    mov ah, 2Ah
    int 21h     ; AL = day of week (0=Sunday), DL = day, DH = month, CX = year
    
    ; Add day of week name
    push ax     ; Save AL (day of week)
    push cx     ; Save CX (year)
    push dx     ; Save DX (day, month)
    
    xor ah, ah  ; Clear AH
    mov al, al  ; AL already has day of week (0-6)
    mov cl, 9   ; Each day name is 9 bytes
    mul cl      ; AX = AL * 9
    mov di, offset day_names
    add di, ax  ; DI points to correct day name
    
    mov cx, 9   ; Copy day name (up to 9 chars)
copy_day_name:
    mov al, [di]
    cmp al, ' '
    je day_name_end
    mov [si], al
    inc si
    inc di
    loop copy_day_name
day_name_end:
    
    ; Add comma and space
    mov byte ptr [si], ','
    inc si
    mov byte ptr [si], ' '
    inc si
    
    ; Restore registers
    pop dx      ; Restore DX (day, month)
    pop cx      ; Restore CX (year)
    pop ax      ; Restore AX (day of week)
    
    ; Add month name
    push cx     ; Save CX (year)
    push dx     ; Save DX (day, month)
    
    xor al, al
    mov al, dh  ; AL = month (1-12)
    dec al      ; Convert to 0-based index (0-11)
    mov cl, 9   ; Each month name is 9 bytes
    mul cl      ; AX = AL * 9
    mov di, offset month_names
    add di, ax  ; DI points to correct month name
    
    mov cx, 9   ; Copy month name (up to 9 chars)
copy_month_name:
    mov al, [di]
    cmp al, ' '
    je month_name_end
    mov [si], al
    inc si
    inc di
    loop copy_month_name
month_name_end:
    
    ; Add space
    mov byte ptr [si], ' '
    inc si
    
    ; Restore registers
    pop dx      ; Restore DX (day, month)
    pop cx      ; Restore CX (year)
    
    ; Add day of month
    mov al, dl  ; AL = day of month (1-31)
    xor ah, ah
    mov bl, 10
    div bl      ; AL = tens, AH = ones
    
    cmp al, 0
    je skip_tens
    add al, '0'
    mov [si], al
    inc si
skip_tens:
    add ah, '0'
    mov [si], ah
    inc si
    
    ; Add comma and space
    mov byte ptr [si], ','
    inc si
    mov byte ptr [si], ' '
    inc si
    
    ; Add year (CX)
    mov ax, cx  ; AX = year
    call WORD_TO_STR
    mov [si], al
    inc si
    mov [si], ah
    inc si
    mov [si], dl
    inc si
    mov [si], dh
    inc si
    
    ; Add space
    mov byte ptr [si], ' '
    inc si
    
    ; Get system time
    mov ah, 2Ch
    int 21h     ; CH = hour, CL = minute, DH = second, DL = hundredths
    
    ; Add hours
    mov al, ch
    call BYTE_TO_STR_PAD
    mov [si], al
    inc si
    mov [si], ah
    inc si
    
    ; Add colon
    mov byte ptr [si], ':'
    inc si
    
    ; Add minutes
    mov al, cl
    call BYTE_TO_STR_PAD
    mov [si], al
    inc si
    mov [si], ah
    inc si
    
    ; Add colon
    mov byte ptr [si], ':'
    inc si
    
    ; Add seconds
    mov al, dh
    call BYTE_TO_STR_PAD
    mov [si], al
    inc si
    mov [si], ah
    inc si
    
    ; Add terminator
    mov byte ptr [si], '$'
    
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
ADD_SYSTEM_TIME endp

CLEAN_MATRIX proc
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    mov si, offset matrix
    mov di, offset cleaned_matrix
    mov cx, 28
clean_loop:
    mov al, [si]
    cmp al, '0'
    jb not_a_digit
    cmp al, '9'
    ja not_a_digit
    mov [di], al
    jmp next_char
not_a_digit:
    mov byte ptr [di], '0'
next_char:
    inc si
    inc di
    loop clean_loop
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
CLEAN_MATRIX endp

DISPLAY_CLEANED_MATRIX proc
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    mov ah, 02h
    mov bh, 0
    mov dh, 5
    mov dl, 0
    int 10h
    mov si, offset cleaned_matrix
    mov di, offset matrix
    mov cx, 7
clean_display_row:
    mov ah, 09h
    mov dx, offset center_space
    int 21h
    mov bx, 4
clean_display_col:
    mov dl, [si]
    push si
    sub si, offset cleaned_matrix
    add si, offset matrix
    mov dh, [si]
    pop si
    cmp dh, '0'
    jb was_replaced
    cmp dh, '9'
    ja was_replaced
    push dx
    mov ah, 09h
    mov dx, offset white_color
    int 21h
    pop dx
    mov ah, 02h
    int 21h
    push dx
    mov ah, 09h
    mov dx, offset reset_color
    int 21h
    pop dx
    jmp char_clean_displayed
was_replaced:
    push dx
    mov ah, 09h
    mov dx, offset red_color
    int 21h
    pop dx
    mov ah, 02h
    int 21h
    push dx
    mov ah, 09h
    mov dx, offset reset_color
    int 21h
    pop dx
char_clean_displayed:
    mov ah, 09h
    mov dx, offset space
    int 21h
    inc si
    inc di
    dec bx
    jnz clean_display_col
    mov ah, 09h
    mov dx, offset newline
    int 21h
    dec cx
    jnz clean_display_row
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
DISPLAY_CLEANED_MATRIX endp

NORMALIZE_MATRIX proc
    push ax
    push bx
    push cx
    push si
    push di
    mov si, offset cleaned_matrix
    mov di, offset cleaned_matrix
    mov cx, 28
normalize_loop:
    mov al, [si]
    sub al, '0'
    cmp al, 5
    jb less_than_5
    mov byte ptr [di], '1'
    jmp continue_norm
less_than_5:
    mov byte ptr [di], '0'
continue_norm:
    inc si
    inc di
    loop normalize_loop
    pop di
    pop si
    pop cx
    pop bx
    pop ax
    ret
NORMALIZE_MATRIX endp

DISPLAY_NORMALIZED_MATRIX proc
    push ax
    push bx
    push cx
    push dx
    push si
    mov ah, 02h
    mov bh, 0
    mov dh, 5
    mov dl, 0
    int 10h
    mov si, offset cleaned_matrix
    mov cx, 7
norm_display_row:
    mov ah, 09h
    mov dx, offset center_space
    int 21h
    mov bx, 4
norm_display_col:
    mov dl, [si]
    mov ah, 02h
    int 21h
    mov ah, 09h
    mov dx, offset space
    int 21h
    inc si
    dec bx
    jnz norm_display_col
    mov ah, 09h
    mov dx, offset newline
    int 21h
    dec cx
    jnz norm_display_row
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
DISPLAY_NORMALIZED_MATRIX endp

CALCULATE_SUM_VECTOR proc
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    mov si, offset cleaned_matrix
    mov di, offset sum_vect
    mov cx, 7
sum_row_loop:
    xor ax, ax
    mov bx, 4
sum_col_loop:
    mov dl, [si]
    sub dl, '0'
    add al, dl
    inc si
    dec bx
    jnz sum_col_loop
    mov [di], al
    inc di
    dec cx
    jnz sum_row_loop
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
CALCULATE_SUM_VECTOR endp

DISPLAY_MATRIX_WITH_ROW_SUMS proc
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    mov ah, 02h
    mov bh, 0
    mov dh, 5
    mov dl, 0
    int 10h
    mov si, offset cleaned_matrix
    mov di, offset sum_vect
    mov cx, 7
row_sums_display_row:
    mov ah, 09h
    mov dx, offset center_space
    int 21h
    mov bx, 4
row_sums_display_col:
    mov dl, [si]
    mov ah, 02h
    int 21h
    mov ah, 09h
    mov dx, offset space
    int 21h
    inc si
    dec bx
    jnz row_sums_display_col
    mov ah, 09h
    mov dx, offset green_color
    int 21h
    mov al, [di]
    add al, '0'
    mov dl, al
    mov ah, 02h
    int 21h
    mov ah, 09h
    mov dx, offset reset_color
    int 21h
    mov ah, 09h
    mov dx, offset newline
    int 21h
    inc di
    dec cx
    jnz row_sums_display_row
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
DISPLAY_MATRIX_WITH_ROW_SUMS endp

CALCULATE_COL_SUM_VECTOR proc
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    mov di, offset col_sum_vect
    mov cx, 4
    mov bx, cx
col_sum_init_loop:
    mov byte ptr [di], 0
    inc di
    dec bx
    jnz col_sum_init_loop
    mov si, offset cleaned_matrix
    mov cx, 4
col_sum_col_loop:
    mov di, offset col_sum_vect
    add di, cx
    dec di
    mov bx, 7
    mov dx, cx
col_sum_row_loop:
    push si
    mov cl, 4
    sub cl, dl
    xor ch, ch
    add si, cx
    mov al, [si]
    sub al, '0'
    add [di], al
    pop si
    add si, 4
    dec bx
    jnz col_sum_row_loop
    mov cx, dx
    mov si, offset cleaned_matrix
    dec cx
    jnz col_sum_col_loop
    mov di, offset col_sum_vect
    mov al, [di+1]    
    mov ah, [di+2]    
    mov [di+1], ah    
    mov [di+2], al    
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
CALCULATE_COL_SUM_VECTOR endp

DISPLAY_MATRIX_COMPACT_WITH_SUMS proc
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    mov ah, 02h
    mov bh, 0
    mov dh, 5
    mov dl, 0
    int 10h
    mov si, offset cleaned_matrix
    mov di, offset sum_vect
    mov cx, 7
compact_display_row:
    mov ah, 09h
    mov dx, offset center_space
    int 21h
    mov bx, 4
compact_display_col:
    mov dl, [si]
    mov ah, 02h
    int 21h
    mov ah, 09h
    mov dx, offset space
    int 21h
    inc si
    dec bx
    jnz compact_display_col
    mov ah, 09h
    mov dx, offset green_color
    int 21h
    mov al, [di]
    add al, '0'
    mov dl, al
    mov ah, 02h
    int 21h
    mov ah, 09h
    mov dx, offset reset_color
    int 21h
    mov ah, 09h
    mov dx, offset newline
    int 21h
    inc di
    dec cx
    jnz compact_display_row
    mov ah, 09h
    mov dx, offset center_space
    int 21h
    mov si, offset col_sum_vect
    mov cx, 4
col_sum_display:
    mov ah, 09h
    mov dx, offset yellow_color
    int 21h
    mov dl, [si]
    add dl, '0'
    mov ah, 02h
    int 21h
    mov ah, 09h
    mov dx, offset reset_color
    int 21h
    mov ah, 09h
    mov dx, offset space
    int 21h
    inc si
    dec cx
    jnz col_sum_display
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
DISPLAY_MATRIX_COMPACT_WITH_SUMS endp

HORIZONTAL_REFLECTION proc
    push ax
    push bx
    push cx
    push si
    push di
    mov cx, 3
    mov si, offset cleaned_matrix
    mov di, offset cleaned_matrix + 24
horiz_swap_loop:
    mov al, [si+0]
    mov ah, [di+0]
    mov [si+0], ah
    mov [di+0], al
    mov al, [si+1]
    mov ah, [di+1]
    mov [si+1], ah
    mov [di+1], al
    mov al, [si+2]
    mov ah, [di+2]
    mov [si+2], ah
    mov [di+2], al
    mov al, [si+3]
    mov ah, [di+3]
    mov [si+3], ah
    mov [di+3], al
    add si, 4
    sub di, 4
    dec cx
    jnz horiz_swap_loop
    pop di
    pop si
    pop cx
    pop bx
    pop ax
    ret
HORIZONTAL_REFLECTION endp

DISPLAY_REFLECTED_MATRIX proc
    push ax
    push bx
    push cx
    push dx
    push si
    mov ah, 02h
    mov bh, 0
    mov dh, 5
    mov dl, 0
    int 10h
    mov si, offset cleaned_matrix
    mov cx, 7
reflect_display_row:
    mov ah, 09h
    mov dx, offset center_space
    int 21h
    mov bx, 4
reflect_display_col:
    mov ah, 09h
    mov dx, offset white_color
    int 21h
    mov dl, [si]
    mov ah, 02h
    int 21h
    mov ah, 09h
    mov dx, offset reset_color
    int 21h
    mov ah, 09h
    mov dx, offset space
    int 21h
    inc si
    dec bx
    jnz reflect_display_col
    mov ah, 09h
    mov dx, offset newline
    int 21h
    dec cx
    jnz reflect_display_row
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
DISPLAY_REFLECTED_MATRIX endp

VERTICAL_REFLECTION proc
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    mov si, offset cleaned_matrix
    mov di, offset cleaned_matrix
    mov cx, 7
vert_reflect_row:
    mov al, [si+0]
    mov ah, [si+3]
    mov [di+0], ah
    mov [di+3], al
    mov al, [si+1]
    mov ah, [si+2]
    mov [di+1], ah
    mov [di+2], al
    add si, 4
    add di, 4
    dec cx
    jnz vert_reflect_row
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
VERTICAL_REFLECTION endp

DISPLAY_VERTICAL_REFLECTED_MATRIX proc
    push ax
    push bx
    push cx
    push dx
    push si
    mov ah, 02h
    mov bh, 0
    mov dh, 5
    mov dl, 0
    int 10h
    mov si, offset cleaned_matrix
    mov cx, 7
vert_reflect_display_row:
    mov ah, 09h
    mov dx, offset center_space
    int 21h
    mov bx, 4
vert_reflect_display_col:
    mov ah, 09h
    mov dx, offset white_color
    int 21h
    mov dl, [si]
    mov ah, 02h
    int 21h
    mov ah, 09h
    mov dx, offset reset_color
    int 21h
    mov ah, 09h
    mov dx, offset space
    int 21h
    inc si
    dec bx
    jnz vert_reflect_display_col
    mov ah, 09h
    mov dx, offset newline
    int 21h
    dec cx
    jnz vert_reflect_display_row
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
DISPLAY_VERTICAL_REFLECTED_MATRIX endp

code ends
end start
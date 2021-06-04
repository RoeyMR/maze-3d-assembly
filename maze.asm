IDEAL
MODEL small
STACK 100h
DATASEG

wid equ 4 ; width - from 1 to 14
height equ 4 ; height - from 1 to 8

coord equ 10
prop equ 2
; --------------------------
; Your variables here

mode db height*wid*4 dup(0) ;2d array that saves the mode of the walls (open/closed)
colors dw height*wid*4 dup(0) ;2d array that saves the color of each wall
blocks db height*wid dup (0)
depth_rectangles dw 0, 0, 319, 0, 0, 199, 319, 199, 0-320, ?, 319+320,  80, 50, 240, 50, 80, 150, 240, 150, 80 - (240-80), ?, 240+(240-80),  120, 75, 200, 75, 120, 125, 200, 125, 120-(200-120), ?, 200+(200-120),  140, 88, 180, 88, 140, 112, 180, 112, 140-(180-140), ?, 180+(180-140),   150, 94, 170, 94, 150, 106, 170, 106, 150-(170-150), ?, 170+(170-150) ;araay that saves the locations of the corners of the rectangles
orientation dw 0-4, wid*4, 4, 0-wid*4
seed dw ? ;the seed for the LFSR
view db 0
char dd ? ;the last location and orientation of the character (so I can delete it after it moves)
coins_amount db 0 ;the amount of coin blocks



opening_screen  db '                                                                                '
				db '                                          ___________________________________   '
				db '                                          | _____ |   | ___ | ___ ___ | |   | | '
				db '                                          | |   | |_| |__ | |_| __|____ | | | | '
				db '                                          | | | |_________|__ |______ |___|_| | '
				db '     ;;;;;;;;;     ;;    ;;     ;;;;;;;;  | |_|   | _______ |______ |   | ____| '
				db '     ;;;;;;;;;     ;;    ;;     ;;        | ___ | |____ | |______ | |_| |____ | '
				db '        ;;         ;;;;;;;;     ;;;;;;;;  |___|_|____ | |   ___ | |________ | | '
				db '        ;;         ;;;;;;;;     ;;;;;;;;  |   ________| | |__ | |______ | | | | '
				db '        ;;         ;;    ;;     ;;;       | | | ________| | __|____ | | | __| | '
				db '        ;;         ;;    ;;     ;;;;;;;;  |_| |__ |   | __|__ | ____| | |_| __| '
				db '                                          |   ____| | |____ | |__ |   |__ |__ | '
				db '                                          | |_______|_______|___|___|___|_____| '
				db '                                                                                '
				db '    ;;;    ;;;       ;;;;;;       ;;;;;;;;;;     ;;;;;;;;                       '
				db '    ;;;;; ;;;;      ;;    ;;             ;;;     ;;            Press Enter      '
				db '    ;; ;;;; ;;     ;;;;;;;;;;         ;;;;       ;;;;;;;;        To Start       '
				db '    ;;      ;;     ;;      ;;      ;;;;          ;;;;;;;;                       '
				db '    ;;      ;;     ;;      ;;     ;;             ;;;                            '
				db '    ;;      ;;     ;;      ;;     ;;;;;;;;;;     ;;;;;;;;      Press i For      '
				db '                                                               Instructions     '
				db '  Made by Roey Moses Rivlin                                                     '
				db '                              Press c to increase the amount of coin blocks |0| $'
	  
;settings  db '                                                                      ',13,10
;	  db '                                                                      ',13,10
;	  db '                                                                      ',13,10
;	  db '                                                                      ',13,10
;	  db '       Press c to increase coin blocks  |0|                           ',13,10
;	  db '                                                                      ',13,10
;	  db '                                                                      ',13,10
;	  db '                                                                      ',13,10
;	  db '                                                                      ',13,10
;	  db '                                                                      ',13,10
;	  db '                                                                      ',13,10
;	  db '                                                                      ',13,10
;	  db '                                                                      ',13,10
;	  db '                                                                      ',13,10
;	  db '                                                                      ',13,10
;	  db '                                                                      ',13,10
;	  db '                                                                      ',13,10
;	  db '                                                                      ',13,10
;	  db '                                                                      ',13,10
;	  db '                                                                      ',13,10
;	  db '                                                                      ',13,10
;	  db '                                                                      ',13,10


; --------------------------
CODESEG


proc black
push di
push ax
	mov di, 0
	here:
	mov al, 0
	mov [es:di], al
	add di, 1
	cmp di, 200*320
	jnz here
pop ax
pop di
ret
endp


proc random ;proc that calculates pseudo random numbers (without waiting) based on LFSR https://en.wikipedia.org/wiki/Linear-feedback_shift_register#Xorshift_LFSRs
push bp
mov bp, sp
push ax
push cx
push bx
	mov bx, 0
	generate_rand:
	mov ax, [bp+4]
	mov cx, ax
	and cx, 1
	shl cx, 2
	xor ax, cx
	mov cx, ax
	and cx, 100b
	shl cx, 1
	xor ax, cx
	mov cx, ax
	and cx, 1000b
	shl cx, 2
	xor ax, cx
	and ax, 100000b
	shl ax, 10
	shr [word ptr bp+4], 1
	or [bp+4], ax
	inc bx
	cmp bx, 3
	jne generate_rand
pop bx
pop cx
pop ax
pop bp
ret
endp

proc draw_char ;proc that gets the location of the square that the character is on and draws the character in that location on the screen (used in 2d view)
push bp
mov bp, sp
push di
push ax
push bx
	mov ax, [bp+8] ;the color of the character (red - to draw it and black - to delete it)
	mov bx, [bp+6]
	mov di, [bp+4]
	sub di, 320*10
	add di, 10
	mov [es:di], al
	mov [es: di - 1], al
	mov [es: di + 1], al
	mov [es:di + 320], al
	mov [es: di + 320 + 1], al
	mov [es:di + 320 - 1], al
	mov [es:di - 320], al
	mov [es:di - 320 + 1], al
	mov [es:di - 320 - 1], al
	cmp bx, 0
	je orie_left
	cmp bx, 1
	je orie_up
	cmp bx, 2
	je orie_right
	mov [es:di + 320], al
	mov [es:di + 320*2], al
	mov [es:di + 320*3], al
	mov [es:di + 320*4], al
	jmp orie_drawn
	orie_left:
	mov [es:di - 1], al
	mov [es:di - 2], al
	mov [es:di - 3], al
	mov [es:di - 4], al
	jmp orie_drawn
	orie_up:
	mov [es:di - 320], al
	mov [es:di - 320*2], al
	mov [es:di - 320*3], al
	mov [es:di - 320*4], al
	jmp orie_drawn
	orie_right:
	mov [es:di + 1], al
	mov [es:di + 2], al
	mov [es:di + 3], al
	mov [es:di + 4], al
	orie_drawn:
pop bx
pop ax
pop di
pop bp
ret 6
endp

proc outline ;proc that draws the outlines of the maze
push bp
mov bp, sp
push di
push ax
push cx
push si
	mov si, [bp+4]
	mov di, 20*320*(8 - height + 1) + 20
	mov cx, 20*320*(8 - height + 1) + (320 - 20 - (14 - wid)*20)
	mov al, 2h
	line:
		mov [es:di], al
		inc di
		cmp di, cx
		jne line
		add di, 20*320 - (320 - 20 - 20 - (14 - wid)*20)
		add cx, 20*320
		cmp cx, (200-20) * 320 + (320 - 20 - (14 - wid)*20)
		jbe line
	mov di, 20*320*(8 - height + 1) + 20
	mov cx, (200-20)*320 + 20
	mov al, 2h
	column:
		mov [es:di], al
		add di, 320
		cmp di, cx
		jne column
		add di, 20 - (200 - 20 - (8 - height + 1)*20)*320
		add cx, 20
		cmp cx, (200-20)*320 + (320 - 20 - (14 - wid)*20)
		jbe column
	mov di, (200-20)*320+40
	mov al, 0
	mov cx, (200-20)*320+20
	delete:
	mov [es:di], al
	dec di
	cmp di, cx
	jae delete
pop si
pop cx
pop ax
pop di
pop bp
ret 2
endp

proc draw_side ;proc that gets 
push bp
mov bp, sp
push di
push ax
	mov ax, [bp+8]
	mov di, [bp+6]
	add di, [bp+4]
	inc ax
	shl ax, 1 ;multiplies by 2
	add di, ax
	push 0fh
	push [di]
	push [di - 11*2]
	push [di+2]
	push [di+2]
	call draw_line
	push 0fh
	push [di+8]
	push [di - 11*2+8]
	push [di+10]
	push [di+10]
	call draw_line
pop ax
pop di
pop bp
ret 6
endp

proc draw_3d ;proc that gets the location of the character, the location of the array of the maze, the orientation and the location of the corners of the rectanglesdraws a 3d presentation of the maze
push bp
mov bp, sp
push si
push cx
push dx
push bx
push ax
push di
	mov di, [bp+10]
	mov bx, [bp+8]
	mov si, [bp+6]
	mov cx, [bp+4]
	add si, cx
	add si, [bp+12] ;the orientation
	mov [bp+6], si
	mov dx, 0
	shl [word ptr bp+12], 1
	add di, [bp+12]
	mov di, [di]
	shr [word ptr bp+12], 1
	mov [bp+4], di
	push bx
	push dx
	call draw_rect
	check_barrier:
	add dx, 11*2
	mov ax, 0-1
	push di
	push si
	check_sides:
	add bx, dx
	push ax
	inc ax
	shl ax, 1
	add bx, ax
	pop ax
	
	push si
	
	sub si, [bp+12]
	mov di, [bp+12]
	add di, ax
	and di, 11b
	
	add si, di
	cmp [byte ptr si], 1
	je side_open
	jmp side_closed
	side_open:
	sub si, di
	add si, [bp+12]
	push si
	push dx
	
	push di
	shl di, 1
	add di, [bp+10]
	add si, [di]
	pop di
	
	cmp [byte ptr si], 1
	je side_front_open
	push di
	mov di, si
	shl di, 1
	add di, [bp+14]
	
	push [di]
	push [bx]
	push [bx+2]
	push [bx - 11*2]
	push [bx+2]
	push [bx+8]
	push [bx+10]
	push [bx - 11*2+8]
	push [bx+10]
	call fill
	
	pop di
	
	;corrects the outline
	push 0fh
	push [bx - 11*2]
	push [bx - 11*2]
	push [bx+2]
	push [bx+10]
	call draw_line
	jmp side_front_closed
	
	side_front_open:
	cmp dx, 11*2*4
	jne continue_checking_side_front
	jmp side_front_closed
	continue_checking_side_front:
	push di
	
	push si
	push dx
		continue_checking:
		add si, [bp+4]
		cmp [byte ptr si], 1
		jne side_front_forward_closed
		sub bx, 11*2*3
		cmp bx, [bp+8];if the depth is 3 or 4
		jb side_front_forward_open
		add bx, 11*2*3
		jmp continue_checking_side
		side_front_forward_closed:
		push di
		mov di, si
		shl di, 1
		add di, [bp+14]
		
		push [di]
		push [bx + 11*2 + 16]
		push [bx + 11*2 + 2]
		push [bx]
		push [bx + 11*2 + 2]
		push [bx + 11*2 + 16]
		push [bx + 11*2 + 10]
		push [bx]
		push [bx + 11*2 + 10]
		call fill	

		pop di
		jmp continue_checking_side
		side_front_forward_open:
		add bx, 11*2*3
		
		;;;checks the side front forward forward side mode
			push si
			push ax
				add ax, [bp+12]
				and ax, 11b
				sub si, [bp+12]
				add si, [bp+4]
				add si, ax
				cmp [byte ptr si], 1
				je side_front_forward_forward_side_open
				push di
				mov di, si
				shl di, 1
				add di, [bp+14]
				
				push [bx + 11*2 + 16]
				push [bx + 11*2*2 + 16]
				push [di]
				push [bx + 11*2 + 16]
				push [bx + 11*2 + 2]
				push [bx + 11*2*2 + 16]
				push [bx + 11*2*2 + 2]
				push [bx + 11*2 + 16]
				push [bx + 11*2 + 10]
				push [bx + 11*2*2 + 16]
				push [bx + 11*2*2 + 10]
				call fill_check
				
				pop di
				side_front_forward_forward_side_open:
			pop ax
			pop si

		;draws the diagonals of the side front forward forawrd
		push [bx]
		push [bx + 11*2 + 16]
		push 0fh
		push [bx + 11*2 + 16]
		push [bx + 11*2*2 + 16]
		push [bx + 11*2 + 2]
		push [bx + 11*2*2 + 2]
		call draw_line_check
		
		push [bx]
		push [bx + 11*2 + 16]
		push 0fh
		push [bx + 11*2 + 16]
		push [bx + 11*2*2 + 16]
		push [bx + 11*2 + 10]
		push [bx + 11*2*2 + 10]
		call draw_line_check
		
	continue_checking_side:
			
			;;;checks the side front forward side mode
			push si
			push ax
				add ax, [bp+12]
				and ax, 11b
				sub si, [bp+12]
				add si, ax
				cmp [byte ptr si], 1
				je side_front_forward_side_open
				push di
				mov di, si
				shl di, 1
				add di, [bp+14]
				
				push [bx - 11*2]
				push [bx + 11*2 + 16]
				push [di]
				push [bx + 16]
				push [bx + 2]
				push [bx + 11*2 + 16]
				push [bx + 11*2 + 2]
				push [bx + 16]
				push [bx + 10]
				push [bx + 11*2 + 16]
				push [bx + 11*2 + 10]
				call fill_check
				
				pop di
				;;;;corrects the outline
				push 0fh
				push [bx - 11*2]
				push [bx - 11*2]
				push [bx + 2]
				push [bx + 10]
				call draw_line
				side_front_forward_side_open:
			pop ax
			pop si
			
		;draws the outline of the side front forward
		push 0fh
		push [bx + 11*2 + 16]
		push [bx]
		push [bx + 11*2 + 2]
		push [bx + 11*2 + 2]
		call draw_line
		push 0fh
		push [bx + 11*2 + 16]
		push [bx]
		push [bx + 11*2 + 10]
		push [bx + 11*2 + 10]
		call draw_line
		
		push 0fh
		push [bx + 11*2 + 16]
		push [bx + 11*2 + 16]
		push [bx + 11*2 + 2]
		push [bx + 11*2 + 10]
		call draw_line
		
		;draws the diagonals of the side front forward
		push [bx - 11*2]
		push [bx + 11*2 + 16]
		push 0fh
		push [bx + 16]
		push [bx + 11*2 + 16]
		push [bx+2]
		push [bx + 11*2 + 2]
		call draw_line_check
		
		push [bx - 11*2]
		push [bx + 11*2 + 16]
		push 0fh
		push [bx + 16]
		push [bx + 11*2 + 16]
		push [bx+10]
		push [bx + 11*2 + 10]
		call draw_line_check
	pop dx
	pop si
	pop di
	
	side_front_closed:
	pop dx
	pop si
	push ax
	push [bp+8]
	push dx
	call draw_side
	jmp checked
	side_closed:
	
	push di
	mov di, si
	shl di, 1
	add di, [bp+14]
	
	
	push [di] ;the color
	push [bx] ;the second x coordinate of the second line
	push [bx + 2] ;the second y coordinate of the second line
	push [bx - 11*2] ;the second x coordinate of the first line
	push [bx - 11*2 + 2] ;the second y coordinate of the first line
	push [bx + 8] ;the first x coordinate of the second line
	push [bx + 10] ;the first y coordinate of the second line
	push [bx - 11*2 + 8] ;the first x coordinate of the first line
	push [bx - 11*2 + 10] ;the first y coordinate of the first line
	call fill
	
	pop di
	;corrects the outline
	push 0fh
	push [bx - 11*2]
	push [bx - 11*2 + 8]
	push [bx - 11*2 + 2]
	push [bx - 11*2 + 10]
	call draw_line
	
	
	
	checked:
	mov bx, [bp+8]
	pop si
	cmp ax, 1
	je all_sides_checked
	mov ax, 1
	jmp check_sides
	all_sides_checked:
	pop si
	pop di
	
	
	push bx
	push dx
	call draw_rect ;draws the front
	
	;draws the diagonals
	
	push bx
	add bx, dx
	
		push si
		shr si, 2
		add si, [bp+16]
		cmp [byte ptr si], 0
		je not_coin_block
		
		;;fills the floor accoording to the block that is there
		push 0eh
		push [bx + 8] 
		push [bx + 10] 
		push [bx + 12] 
		push [bx + 14] 
		push [bx - 11*2 + 8] 
		push [bx - 11*2 + 10] 
		push [bx - 11*2 + 12] 
		push [bx - 11*2 + 14] 
		call fill
	not_coin_block:
	pop si
	
	push 0fh
	push [bx]
	push [bx - 11*2]
	push [bx + 2]
	push [bx - 11*2 + 2]
	call draw_line
	
	push 0fh
	push [bx - 11*2 + 4]
	push [bx + 4]
	push [bx - 11*2 + 6]
	push [bx + 6]
	call draw_line
	
	push 0fh
	push [bx + 8]
	push [bx - 11*2 + 8]
	push [bx + 10]
	push [bx - 11*2 + 10]
	call draw_line
	
	push 0fh
	push [bx - 11*2 + 12]
	push [bx + 12]
	push [bx - 11*2 + 14]
	push [bx + 14]
	call draw_line
	
	
	pop bx	
	
	
	cmp [byte ptr si], 0
	je closed
	add si, [bp+4]
	mov di, [bp+10]
	cmp dx, 11*2*4
	je finished_drawing
	jmp check_barrier
	closed:
	push di
	mov di, si
	shl di, 1
	add di, [bp+14]
	
	add bx, dx
	push [di]
	push [bx]
	push [bx+2]
	push [bx+4]
	push [bx+6]
	push [bx+8]
	push [bx+10]
	push [bx+12]
	push [bx+14]
	call fill
	
	pop di
	sub bx, dx
	push bx
	push dx
	call draw_rect
	finished_drawing:

	
pop di
pop ax
pop bx
pop dx
pop cx
pop si
pop bp
ret 14
endp

proc draw_2d ;proc that gets the location of the character and the location of the array of the maze and draws a 2d presentation of the maze
push bp
mov bp, sp
push cx
push si
push di
push dx
push ax
	mov si, [bp+4]
	push si
	call outline
	mov di, 320*(200-20) + 20
	mov cx, 0
	push si
	draw:
	pop si
	push si
	add si, cx
	cmp [byte ptr si + 2], 1
	jne r_not_open
	
		push di
		add di, 20
		mov dx, di
		sub dx, 320*20
		mov al, 0
		right_del:
			mov [es:di], al
			sub di, 320
			cmp di, dx
		jne right_del
		pop di
	
	r_not_open:
	cmp [byte ptr si + 3], 1
	jne d_not_open
	
		push di
		mov dx, di
		add dx, 20
		mov al, 0
		down_del:
			mov [es:di], al
			inc di
			cmp di, dx
		jne down_del
		pop di
	
	d_not_open:
	
	add cx, 4
	mov dl, wid*4
	mov ax, cx
	div dl
	cmp ah, 0
	je next_line
	add di, 20
	jmp done
	next_line:
	sub di, 320*20 + (320-20-20 - (14 - wid + 1)*20)
	done:
	cmp cx, height*wid*4
	jne draw
	pop si
pop ax
pop dx
pop di
pop si
pop cx
pop bp
ret 2
endp

proc apply_changes
push bp
mov bp, sp
push di
push dx
push cx
push si
push ax
	
	mov si, [bp+4]
	mov di, 200 - 20
	mov dx, 20
	mov cx, 0

	check_changes:
		
	;;;fills the block with whatever there is there
	
	push di
	push dx
	
	sub di, 5
	add dx, 5 ;makes it so the coin blocks will be in the middle of the block
	
	;draws the coin blocks on the 2d screen
	push [si]
	push dx
	push di
		add dx, 10
	push dx
	push di
		sub dx, 10
		sub di, 10
	push dx
	push di
		add dx, 10
	push dx
	push di
	call fill
	
	
	pop dx
	pop di
	
	push cx
	
	shl cx, 2
	cmp cx, [bp+10] ;the last location of the character
	jne dont_delete_char
	push dx
		push di
		push dx
		call convert
		pop dx
		
		push 0
		push [bp+12] ;the last orientation of the character
		push dx
		call draw_char
		
	pop dx
	
	dont_delete_char:
	cmp cx, [bp+6] ;the location of the character
	jne dont_draw_char
	push dx
		push di
		push dx
		call convert
		pop dx
		
		push 4
		push [bp+8] ;the orientation
		push dx
		call draw_char
			
	pop dx
	
	dont_draw_char:
	pop cx
	inc cx
	inc si
	cmp cx, height*wid
	je finished_checking
	add dx, 20
	
	push dx
	mov dl, wid
	mov ax, cx
	div dl
	pop dx
	
	cmp ah, 0
	je move_to_next_line
	jmp check_changes
	move_to_next_line:
	mov dx, 20
	sub di, 20
	jmp check_changes
	finished_checking:
pop ax
pop si
pop cx
pop dx
pop di
pop bp
ret 10
endp

proc fill_check
push bp
mov bp, sp
push dx
push di
push si
push bx
push ax
push cx
	mov dx, [bp+4] ;first y coordinate of the first line
	mov di, [bp+6] ;first x coordinate of the first line
	mov bx, [bp+8] ;first y coordinate of the second line
	mov si, [bp+10] ;first x coordinate of the second line
	
	
	push [bp+12] ;second y coordinate of the first line
	push dx
	call calculate_length
	pop dx
	
	push [bp+14] ;second x coordinate of the first line
	push di
	call calculate_length
	pop di
	
	push [bp+16] ;second y coordinate of the second line
	push bx
	call calculate_length
	pop bx
	
	push [bp+18] ;second x coordinate of the second line
	push si
	call calculate_length
	pop si
	
	push si
	push di
	call bigger
	pop si
	
	push bx
	push dx
	call bigger
	pop bx

	push bx
	push si
	call bigger
	pop ax
	
	;the original values (coordinates)
	mov dx, [bp+4]
	mov di, [bp+6]
	mov bx, [bp+8]
	mov si, [bp+10]
	
	sub [bp+12], dx ;first line y delta
	sub [bp+14], di ;first line x delta
	sub [bp+16], bx ;second line y delta
	sub [bp+18], si ;second line x delta
	
	mov cx, 0
	fill_check_for_loop:
	push [bp+24] ;first border
	push [bp+22] ;second border
	push [bp+20] ;the color
	push di ;first x coordinate
	push si;second x coordinate
	push dx;first y coordinate
	push bx;second y coordinate
	call draw_line_check
	
	inc cx
	
	push ax
	push cx
	push [bp+12]
	call calculate_coordinate
	pop dx
	add dx, [bp+4]
	
	push ax
	push cx
	push [bp+14]
	call calculate_coordinate
	pop di
	add di, [bp+6]
	
	push ax
	push cx
	push [bp+16]
	call calculate_coordinate
	pop bx
	add bx, [bp+8]
	
	push ax
	push cx
	push [bp+18]
	call calculate_coordinate
	pop si
	add si, [bp+10]
	
	cmp cx, ax
	jbe fill_check_for_loop
pop cx
pop ax
pop bx
pop si
pop di
pop dx
pop bp
ret 22
endp

proc fill ;proc that gets the x and y coordinates of 4 corners and a color and fills that shape with the color
push bp
mov bp, sp
push dx
push di
push si
push bx
push ax
push cx
	mov dx, [bp+4] ;first y coordinate of the first line
	mov di, [bp+6] ;first x coordinate of the first line
	mov bx, [bp+8] ;first y coordinate of the second line
	mov si, [bp+10] ;first x coordinate of the second line
	
	
	push [bp+12] ;second y coordinate of the first line
	push dx
	call calculate_length
	pop dx
	
	push [bp+14] ;second x coordinate of the first line
	push di
	call calculate_length
	pop di
	
	push [bp+16] ;second y coordinate of the second line
	push bx
	call calculate_length
	pop bx
	
	push [bp+18] ;second x coordinate of the second line
	push si
	call calculate_length
	pop si
	
	push si
	push di
	call bigger
	pop si
	
	push bx
	push dx
	call bigger
	pop bx

	push bx
	push si
	call bigger
	pop ax
	
	;the original values (coordinates)
	mov dx, [bp+4]
	mov di, [bp+6]
	mov bx, [bp+8]
	mov si, [bp+10]
	
	sub [bp+12], dx ;first line y delta
	sub [bp+14], di ;first line x delta
	sub [bp+16], bx ;second line y delta
	sub [bp+18], si ;second line x delta
	
	mov cx, 0
	fill_for_loop:
	push [bp+20] ;the color
	push di ;first x coordinate
	push si;second x coordinate
	push dx;first y coordinate
	push bx;second y coordinate
	call draw_line
	
	inc cx
	
	push ax
	push cx
	push [bp+12]
	call calculate_coordinate
	pop dx
	add dx, [bp+4]
	
	push ax
	push cx
	push [bp+14]
	call calculate_coordinate
	pop di
	add di, [bp+6]
	
	push ax
	push cx
	push [bp+16]
	call calculate_coordinate
	pop bx
	add bx, [bp+8]
	
	push ax
	push cx
	push [bp+18]
	call calculate_coordinate
	pop si
	add si, [bp+10]
	
	cmp cx, ax
	jbe fill_for_loop
pop cx
pop ax
pop bx
pop si
pop di
pop dx
pop bp
ret 18
endp

proc calculate_coordinate
push bp
mov bp, sp
push si
push cx
push ax
push dx
	mov ax, [bp+4] ;delta
	mov cx, [bp+6] ;for loop 
	mov si, [bp+8] ;max length        
	cmp ax, 0
	jl negetive_delta
	mul cx
	div si
	jmp end_of_proc
	negetive_delta:
	imul cx
	idiv si
	end_of_proc:
	mov [bp+8], ax
pop dx
pop ax
pop cx
pop si
pop bp
ret 4
endp
	

proc bigger ;proc that gets 2 numbers and returns the biggest value of them
push bp
mov bp, sp
push dx
push di
	mov dx, [bp+4]
	mov di, [bp+6]
	cmp di, dx
	jna return
	xor dx, di
	xor di, dx
	xor dx, di
	return:
	mov [bp+6], dx
pop di
pop dx
pop bp
ret 2
endp
	
proc convert ;proc that gets x and y coordinates and returns location on the screen accoording to those coordinates
push bp
mov bp, sp
push di 
push dx
push ax 
	mov di, [bp+4] ;x coordinate
	mov dx, [bp+6] ;y coordinate
	mov ax, 320
	mul dx
	add ax, di
	mov [bp+6], ax
pop ax
pop dx
pop di
pop bp
ret 2
endp

proc calculate_length ;proc that gets 2 coordinates (both x or both y) and returns the length of a straight line
push bp
mov bp, sp
push dx
push di
	mov dx, [bp+6] ;first coordinate
	mov di, [bp+4] ;second coordinate
	cmp dx, di
	jl len
	sub dx, di
	jmp return_value
	len:
	sub di, dx
	mov dx, di
	return_value:
	mov [bp+6], dx
pop di
pop dx
pop bp
ret 2
endp

proc draw_line
push bp
mov bp, sp
push di
push dx
push bx
push si
push ax
push cx
	mov dx, [bp+4] ;contains the first y coordinate
	mov bx, [bp+6] ;contains the second y coordinate
	mov di, [bp+8] ;contains the first x coordinate
	mov si, [bp+10] ;contains the second x coordinate

		mov cx, 0
		sub [bp+6], dx ;delta y
		sub [bp+10], di ;delta x
		
		push dx
		push bx
		call calculate_length
		pop bx
		push di
		push si
		call calculate_length
		pop si
				
		push bx
		push si
		call bigger
		pop si

	
	for_loop:
			push dx ;y coordinate
			push di ;x coordinate
			call convert
			pop di
			mov ax, [bp+12] ;the color
			mov [es:di], al
		inc cx
		
		push si
		push cx
		push [bp+10]
		call calculate_coordinate
		pop di
		add di, [bp+8]

		push si
		push cx
		push [bp+6]
		call calculate_coordinate
		pop dx
		add dx, [bp+4]
				
		cmp cx, si
		jbe for_loop
pop cx
pop ax	
pop si
pop bx
pop dx
pop di
pop bp
ret 10
endp

proc draw_line_check ;proc that draws a line, but checks before if the coordinates are in the range of the screen
push bp
mov bp, sp
push di
push dx
push bx
push si
push ax
push cx

	mov dx, [bp+4] ;contains the first y coordinate
	mov bx, [bp+6] ;contains the second y coordinate
	mov di, [bp+8] ;contains the first x coordinate
	mov si, [bp+10] ;contains the second x coordinate

	mov cx, [bp+16]
	cmp cx, [bp+14]
	jl left_border
	xor cx, [bp+14]
	xor [bp+14], cx
	xor cx, [bp+14]
	mov [bp+16], cx
	left_border:
	
		mov cx, 0
		sub [bp+6], dx ;delta y
		sub [bp+10], di ;delta x
		
		push dx
		push bx
		call calculate_length
		pop bx
		push di
		push si
		call calculate_length
		pop si
				
		push bx
		push si
		call bigger
		pop si
		
	
	for_loop_check:
		cmp di, [bp + 16] ;right side border
		jl out_of_range
		cmp di, [bp + 14] ;left side border
		jg out_of_range
			push dx ;y coordinate
			push di ;x coordinate
			call convert
			pop di
			mov ax, [bp+12] ;the color
			mov [es:di], al
		out_of_range:
		inc cx
		push si
		push cx
		push [bp+10]
		call calculate_coordinate
		pop di
		add di, [bp+8]

		push si
		push cx
		push [bp+6]
		call calculate_coordinate
		pop dx
		add dx, [bp+4]
				
		cmp cx, si
		jbe for_loop_check
pop cx
pop ax	
pop si
pop bx
pop dx
pop di
pop bp
ret 14
endp


proc draw_rect
push bp
mov bp, sp
push si
push dx
	mov si, [bp+6]
	mov dx, [bp+4]
	add si, dx
	push 0fh ;the color
	push [si + 4] ;second x coordinate
	push [si] ;first x coordinate
	push [si + 6] ;second y coordinate
	push [si + 2] ;first y coordinate
	call draw_line
	
	push 0fh
	push [si + 12]
	push [si + 4]
	push [si + 14]
	push [si + 6]
	call draw_line
	
	push 0fh
	push [si + 12]
	push [si + 8]
	push [si + 14]
	push [si + 10]
	call draw_line
	
	push 0fh
	push [si + 8]
	push [si]
	push [si + 10]
	push [si + 2]
	call draw_line
	
pop dx
pop si
pop bp
ret 4
endp

proc reset_maze
push bp
mov bp, sp
push si
push ax
	mov si, [bp+4]
	mov ax, si
	;jmp exit_2
	add ax, height*wid*4
	reset:
	mov [byte ptr si], 0
	inc si
	cmp si, ax
	jne reset
	exit_2:
pop ax
pop si
pop bp
ret 2
endp

proc find ;proc that finds the closest closed wall to the entrance
push bp
mov bp, sp
push cx
push si
push ax
push dx
push bx
push di
	mov di, [bp+6]
	mov si, [bp+4]
	;;;;;generates a random line
	generate_again:
		push [di] ;the generated number
		call random
		pop [di]
		mov ax, [di]
		and ax, 111b
	cmp ax, height
	jae generate_again
	mov cx, 0
	mov dx, 0
	calculate_line:
		cmp dx, ax
	je continue
	inc dx
	add cx, wid*4
	jmp calculate_line
	continue:	
	mov bx, 0
	search:
	push si	
	add si, cx
	
	
	
	;;;;checks if the square is not opened yet
	cmp [word ptr si], 0
	jne not_found
	cmp [word ptr si + 2], 0
	jne not_found
	
	;;;checks if the square can be connected to the route
	mov ax, cx
	mov dl, wid*4
	div dl
	sub cx, 4
	cmp ah, 0
	je left_row_find
	cmp [word ptr si - 4], 0
	jne is_connected
	cmp [word ptr si - 4 + 2], 0
	jne is_connected
	left_row_find:
	add cx, 4 + 4
	cmp ah, (wid - 1)*4
	je right_row_find
	cmp [word ptr si + 4], 0
	jne is_connected
	cmp [word ptr si + 4 + 2], 0
	jne is_connected
	right_row_find:
	add cx, wid*4 - 4
	cmp cx, (height - 1)*wid*4 - wid*4
	jae top_line_find
	cmp [word ptr si + wid*4], 0
	jne is_connected
	cmp [word ptr si + wid*4 + 2], 0
	jne is_connected
	top_line_find:
	sub cx, wid*4 + wid*4
	cmp cx, wid*4 - wid*4
	jbe not_found
	cmp [word ptr si - wid*4], 0
	jne is_connected
	cmp [word ptr si - wid*4 + 2], 0
	jne is_connected
	add cx, wid*4
	jmp not_found
	
	is_connected:
	pop si
	jmp end_of_searching
	not_found:
	;;;checks if it needs to move to the next line
	add cx, 4
	mov ax, cx
	mov dl, wid*4
	div dl
	cmp ah, 0
	je next_line_find
	;;;;;;;
	pop si
	jmp search
	next_line_find:
	cmp bx, height
	je end_of_maze
	inc bx
	mov ax, cx
	mov dl, wid*4
	div dl
	cmp al, height
	je move_to_bottom
	pop si
	jmp search
	
	move_to_bottom:
	mov cx, 0
	pop si
	jmp search
	
	end_of_maze:
	pop si
	mov cx, 1
	jmp end_of_searching
	
	end_of_searching:
	mov [bp+6], cx
pop di
pop bx
pop dx
pop ax
pop si
pop cx
pop bp
ret 2
endp

	

proc generate ;proc that gets the location of the array of the walls, and earses random walls in the maze in the direction of the exit
push bp
mov bp, sp
push ax
push cx
push dx
push si
push bx
	mov bx, [bp+6]
	mov si, [bp+4]
	mov cx, 0
	push si
	jmp rand
	check: ;checks if there is no more options to go (if it's stuck)
	mov ax, cx
	mov dl, wid*4
	div dl
	cmp ah, 0
	je left_row
	cmp [word ptr si - 4], 0
	jne left_row
	cmp [word ptr si - 4+2], 0
	je rand
	left_row:
	cmp ah, (wid - 1)*4
	je right_row
	cmp [word ptr si + 4], 0
	jne right_row
	cmp [word ptr si + 4+2], 0
	je rand
	right_row:
	cmp cx, (height - 1)*wid*4
	jae top_line
	cmp [word ptr si + wid*4], 0
	jne top_line
	cmp [word ptr si + wid*4+2], 0
	je rand
	top_line:
	cmp cx, wid*4
	jbe bottom_line
	cmp [word ptr si - wid*4], 0
	jne bottom_line
	cmp [word ptr si - wid*4+2], 0
	je rand
	bottom_line:
	mov si, [bp+4]
	push bx
	push si
	call find
	pop cx ;the result
	
	cmp cx, 1
	jne not_the_end
	jmp final_open
	not_the_end:
	;;;;;;;
;;;;;
	rand:
	pop si
	push si
	add si, cx
	
	push [bx] ;the existing generated numbers
	call random
	pop [bx]
	mov ax, [bx]
	and ax, 011b
	;;;;;;;;;;;;
	cmp ax, 0
	je left
	cmp ax, 1
	je right
	cmp ax, 2
	jne not_up
	jmp up
	not_up:
	cmp ax, 3
	jne rand
	jmp down
	
	left:
		;;;;;;checks that the wall that's going to be removed isn't on the left row
		mov ax, cx
		mov dl, wid*4
		div dl
		cmp ah, 0
		je rand
		;;;;;;;;;;;;;;;;
		;;;;;;;;;;;;;;;;checks that the block that's going to be next does'nt have removed walls 
		mov dx, si
		cmp [word ptr si - 4], 0
		jne back_l
		cmp [word ptr si - 4+2], 0
		je open_l
		
		back_l:
		jmp check
		;;;;;;;;;;;;;;;;;
		open_l:
		mov [byte ptr si], 1
		mov [byte ptr si - 4+2], 1
		sub cx, 4
		jmp rand
		
	right:
		;;;;;;;;checks that the wall that's going to be removed isn't on the right row
		mov ax, cx
		mov dl, wid*4
		div dl
		cmp ah, (wid - 1)*4
		je rand
		;;;;;;;;;;;;;;
		;;;;;;;;checks that the block that's going to be next does'nt have removed walls 
		cmp [word ptr si + 4], 0
		jne back_r
		cmp [word ptr si + 4+2], 0
		je open_r
		back_r:
		jmp check
		;;;;;;;;;;;;

		open_r:
		mov [byte ptr si + 2], 1
		mov [byte ptr si  + 4], 1
		add cx, 4
		jmp rand
		
	up:
		;;;;;;checks that the wall that's going to be removed isn't on the top line
		cmp cx, (height - 1)*wid*4
		jb good_2
		jmp rand
		good_2:
		;;;;;;;;;;;;;;;
		;;;;;;;;;;checks that the block that's going to be next does'nt have removed walls 
		cmp [word ptr si + wid*4], 0
		jne back_u
		cmp [word ptr si + wid*4+2], 0
		je open_u
		back_u:
		jmp check
		;;;;;;;;;;;;
		open_u:
		mov [byte ptr si + 1], 1
		mov [byte ptr si + wid*4 + 3], 1
		
		add cx, wid*4
		jmp rand
	
	down:
		;;;;;checks that the wall that's going to be removed isn't on the left row
		cmp cx, wid*4
		ja good
		jmp rand
		good:
		;;;;;;;;;;;;;;
		;;;;;;;;;;;checks that the block that's going to be next does'nt have removed walls 
		cmp [word ptr si - wid*4], 0
		jne back_d
		cmp [word ptr si -wid*4+2], 0
		je open_d
		back_d:
		jmp check
		;;;;;;;;;;;;;;;;;;
		open_d:
		mov [byte ptr si + 3], 1
		mov [byte ptr si - wid*4 + 1], 1									
		sub cx, wid*4
		jmp rand
	final_open:
		pop si
pop bx
pop si
pop dx
pop cx
pop ax
pop bp
ret 4
endp

proc draw_screen
push bp
mov bp, sp
push ax
push dx
;push es
	mov dx, [bp+4]
	mov ah, 9h
	int 21h
	mov ah, 2 ; new line
	mov dl, 10
	int 21h
	mov dl, 13
	int 21h
;pop es
pop dx
pop ax
pop bp
ret 2
endp
	
proc set_colors
push bp
mov bp, sp
push bx
push di
push ax
push si
push cx
push dx
	mov dl, wid*4
	mov si, [bp+8] ;the orientation
	mov bx, [bp+6] ;the location of the array of the colors of the walls
	mov di, [bp+4] ;the location of the seed
	add [word ptr bp+6], height*wid*4*2
	mov cl, wid*4
	set_wall_color:
	;cmp [word ptr bx], 0
	;jne has_color
	push [di]
	call random
	pop [di]
	mov dx, [di]
	and dx, 1111b
	cmp dx, 0fh
	je set_wall_color
	cmp dx, 0
	je set_wall_color
	mov [bx], dx
	add bx, 2
	cmp bx, [bp+6]
	jne set_wall_color
pop dx
pop cx
pop si
pop ax
pop di
pop bx
pop bp
ret 6
endp

proc reset_coin_blocks ;proc that resets the array of the blocks
push bp
mov bp, sp
push si
	mov si, [bp+4]
	add [word ptr bp+4], height*wid
	
	reset_coins:
	mov [byte ptr si], 0
	inc si
	cmp si, [bp+4]
	jne reset_coins
pop si
pop bp
ret 2
endp
	
proc create_coin_blocks ;proc that creates the coin blocks by the given amount in random blocks in the maze
push bp
mov bp, sp
push cx
push bx
push si

	mov si, [bp+6] ;the seed
	mov cx, [bp+4] ;the amount of coins
	xor ch, ch ;deletes the other byte (which is not the amount of the coin blocks)
	create_coin_block:
cmp cx, 0
jbe finished_generating
too_large:
push [si]
call random
pop [si]
mov bx, [si]
xor bh, bh
cmp bx, height*wid
jae too_large
cmp bx, 0
je too_large ;if the coin block is on the character
push bx
add bx, [bp+8]
cmp [byte ptr bx], 0eh
jne set_coin
pop bx
jmp too_large ;if the coin is on another coin 
set_coin:
mov [byte ptr bx], 0eh ;sets the random block to a coin block
pop bx
dec cx
jmp create_coin_block
finished_generating:
pop si
pop bx
pop cx
pop bp
ret 6
endp

proc delay
push ax
push cx
	mov ax, 0
time:
	inc ax
	mov cx, 0
	time2:
		inc cx
		cmp cx, 0fffh
		jne time2
	cmp ax, 0100h
	jne time
pop cx
pop ax
ret
endp

start:
	mov ax, @data
	mov ds, ax
; --------------------------
; Your code here
mov ax, 0b800h
mov es, ax
push offset opening_screen
call draw_screen
wait_for_key:
call delay
mov ah, 1
int 16h
jz wait_for_key
mov dl, ah
mov ah, 0
int 16h
cmp dl, 28 ;if enter was pressed
je start_the_game
cmp dl, 46 ;if c was pressed
jne wait_for_key
cmp [byte ptr offset coins_amount], 9
jne not_max_coins
mov [byte ptr offset coins_amount], -1
not_max_coins:
inc [byte ptr offset coins_amount]
mov al, [offset coins_amount]
add al, 30h
mov [offset opening_screen + 23*80 - 3], al
push offset opening_screen
call draw_screen
jmp wait_for_key

start_the_game:

mov ax, 0a000h
mov es, ax
mov ax, 13h
int 10h
call black 
jmp generate_maze

wait_for_data:

call delay
mov ah, 1
int 16h
jz wait_for_data
mov dl, ah
mov ah, 0
int 16h
cmp dl, 20h
jne right_not_pressed
jmp right_pressed
right_not_pressed:
cmp dl, 1eh
jne left_not_pressed
jmp left_pressed
left_not_pressed:
cmp dl, 11h
jne not_forward
jmp forward
not_forward:
cmp dl, 1fh
jne continue_checking_data
jmp backward
continue_checking_data:
cmp dl, 10h
jne dont_change_view
jmp change_view
dont_change_view:
cmp dl, 34d
jne wait_for_data
generate_maze:
push es
push ax
mov ax, 40h
mov es, ax
generate_seed_again:
mov ax, [es:6Ch]
cmp ax, 0
je generate_seed_again
mov [offset seed], ax
pop ax
pop es

;resets the array of blocks (the coin blocks)
push offset blocks
call reset_coin_blocks

;resets the maze
push offset mode
call reset_maze

;generates the maze
push offset seed
push offset mode
call generate

;sets the colors of the walls
push offset orientation
push offset colors
push offset seed
call set_colors

;sets the coin blocks
push offset blocks
push offset seed
push [offset coins_amount]
call create_coin_blocks

mov [word ptr char], 0

mov cx, 0
mov bx, 1


cmp [byte ptr view], 1
je present_2d
jmp present
present_2d:
call black
push offset mode
call draw_2d
jmp present

change_view:
inc [byte ptr offset view]
cmp [byte ptr offset view], 2
jne _2d
mov [byte ptr offset view], 0
_2d:
call black
push offset mode
call draw_2d
jmp present

right_pressed:
inc bx
and bx, 11b
jmp present

left_pressed:
dec bx
and bx, 11b
jmp present

forward:
mov si, offset mode
add si, cx
add si, bx
cmp [byte ptr si], 0
jne can_move_forward
jmp wait_for_data
can_move_forward:
shl bx, 1
add cx, [offset orientation + bx]
shr bx, 1
jmp present
 
backward:
mov si, offset mode
push bx
add bx, 2
and bx, 11b
add si, bx
add si, cx
pop bx

cmp [byte ptr si], 0
jne can_move_backward
jmp wait_for_data
can_move_backward:
shl bx, 1
sub cx, [offset orientation + bx]
shr bx, 1
present:
mov si, cx
shr si, 2
cmp [byte ptr offset blocks + si], 0
je block_is_empty ;if the character didn't step on a coin block
mov [byte ptr offset blocks + si], 0

;;;plays a note
block_is_empty:
mov si, offset mode
cmp [byte ptr offset view], 1
jne present_3d


;;;applys the changes in 2d (the location of the character and the coin blocks)
push [offset char + 2]
push [offset char]
push bx
push cx
push offset blocks
call apply_changes

mov [offset char], cx ;updates the last location of the character
mov [offset char + 2], bx ;updates the last orientation of the character
jmp wait_for_data
present_3d:
call black

push offset blocks
push offset colors
mov dx, offset depth_rectangles
push bx
push offset orientation ;the orientation
push dx ;the location of the corners of the rectangles
push si ;the location of the maze
push cx ;the location of the character
call draw_3d

mov [offset char], cx ;updates the last location of the character
mov [offset char + 2], bx ;updates the last orientation of the character
jmp wait_for_data

; --------------------------
	
exit:
	mov ax, 4c00h
	int 21h
END start



IDEAL
MODEL small
STACK 100h
DATASEG 

;;;don't set 1X1 maze
wid equ 14 ; width - from 1 to 14
height equ 8 ; height - from 1 to 8



x_scale equ 7
y_scale equ 2
; --------------------------
; Your variables here
mode db height*wid*4 dup(0) ;2d array that saves the mode of the walls (open/closed)
colors dw height*wid*4 dup(0) ;2d array that saves the color of each wall
blocks db height*wid dup (0)
depth_rectangles dw 0, 0, 319, 0, 0, 199, 319, 199, 0-320, ?, 319+320,  80, 50, 240, 50, 80, 150, 240, 150, 80 - (240-80), ?, 240+(240-80),  120, 75, 200, 75, 120, 125, 200, 125, 120-(200-120), ?, 200+(200-120),  140, 88, 180, 88, 140, 112, 180, 112, 140-(180-140), ?, 180+(180-140),   150, 94, 170, 94, 150, 106, 170, 106, 150-(170-150), ?, 170+(170-150) ;araay that saves the locations of the corners of the rectangles
depth_coins dw 80+4*x_scale, 150+4*y_scale, 240-4*x_scale, 150+4*y_scale, 0+8*x_scale, 199-8*y_scale, 319-8*x_scale, 199-8*y_scale,   80-160 + 4*x_scale, 150+4*y_scale, 80-4*x_scale, 150+4*y_scale, 0-320+x_scale, 199-8*y_scale, 0-x_scale, 199-8*y_scale,   240+160-4*x_scale, 150+4*y_scale, 240+4*x_scale, 150+4*y_scale, 319+320-x_scale, 199-8*y_scale, 319+x_scale, 199-8*y_scale
       dw 120+2*x_scale, 125+2*y_scale, 200-2*x_scale, 125+2*y_scale, 80+5*x_scale, 150-2*y_scale, 240-5*x_scale, 150-2*y_scale,   120-80+2*x_scale, 125+2*y_scale, 120-2*x_scale, 125+2*y_scale, 80-160+3*x_scale, 150-2*y_scale, 80-3*x_scale, 150-2*y_scale,   200+80-2*x_scale, 125+2*y_scale, 200+2*x_scale, 125+2*y_scale, 240+160-3*x_scale, 150-2*y_scale, 240+3*x_scale, 150-2*y_scale,       140+x_scale, 112+y_scale, 180-x_scale, 112+y_scale, 120+3*x_scale, 125-2*y_scale, 200-3*x_scale, 125-2*y_scale
	   dw 140-40 + x_scale, 112+y_scale, 140-x_scale, 112+y_scale, 120-80+4*x_scale, 125-2*y_scale, 120-x_scale, 125-2*y_scale,   180+40-x_scale, 112+y_scale, 180+x_scale, 112+y_scale, 200+80-4*x_scale, 125-2*y_scale, 200+x_scale, 125-2*y_scale,     150+x_scale - 2, 106+2, 170-x_scale + 2, 106+2, 140+2*x_scale, 112-y_scale, 180-2*x_scale, 112-y_scale,   150-20+x_scale-2, 106+2, 150-x_scale+2, 106+2, 140-40+x_scale, 112-y_scale, 140-x_scale, 112-y_scale,   170+20-x_scale+2, 106+2, 170+x_scale-2, 106+2, 180+40-x_scale, 112-y_scale, 180+x_scale, 112-y_scale
orientation dw 0-4, wid*4, 4, 0-wid*4
seed dw 0 ;the seed for the LFSR
coins_amount db ? ;the amount of coin blocks
initial_coins_amount db 1;

;;https://www.asciiart.eu/art-and-design/mazes - the web for the ASCII maze

opening_screen_2  db '                                                                                '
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
opening_screen db '    ------------------------------------------------------------------------    '
               db '                                                                                '
               db '                                                                                '
               db '       _________  ___  ___  _______                                             '
               db '      |\___   ___\\  \|\  \|\  ___ \          Made by: Roey Moses Rivlin        '
               db '      \|___ \  \_\ \  \\\  \ \   __/|                                           '
               db '           \ \  \ \ \   __  \ \  \_|/__                                         '
               db '            \ \  \ \ \  \ \  \ \  \_|\ \                                        '
               db '             \ \__\ \ \__\ \__\ \_______\                                       '
               db '              \|__|  \|__|\|__|\|_______|                                       '
			   db '                                                                                '
			   db '                     _____ ______   ________  ________  _______                 '
			   db '                    |\   _ \  _   \|\   __  \|\_____  \|\  ___ \                '
			   db '                    \ \  \\\__\ \  \ \  \|\  \\|___/  /\ \   __/|               '
			   db '                     \ \  \\|__| \  \ \   __  \   /  / /\ \  \_|/__             '
			   db '                      \ \  \    \ \  \ \  \ \  \ /  /_/__\ \  \_|\ \            '
			   db '                       \ \__\    \ \__\ \__\ \__\\________\ \_______\           '
			   db '                        \|__|     \|__|\|__|\|__|\|_______|\|_______|           '
			   db '                                                                                '
			   db '          Press Enter To Start               Press i For Instructions           '
			   db '                                                                                '
			   db '                              Press c to increase the amount of coin blocks |1| '
			   db '    ------------------------------------------------------------------------    $'
			 
ending_screen db '                                                                                '
			  db '                                                                                '
			  db '                                                                                '
			  db '                                                                                '
			  db '     _____                            _         _       _   _                   '                 
              db '    / ____|                          | |       | |     | | (_)                  '
              db '   | |     ___  _ __   __ _ _ __ __ _| |_ _   _| | __ _| |_ _  ___  _ __  ___   '
              db '   | |    / _ \| "_ \ / _` | "__/ _` | __| | | | |/ _` | __| |/ _ \| "_ \/ __|  '
              db '   | |___| (_) | | | | (_| | | | (_| | |_| |_| | | (_| | |_| | (_) | | | \__ \  ' 
              db '    \_____\___/|_| |_|\__, |_|  \__,_|\__|\__,_|_|\__,_|\__|_|\___/|_| |_|___/  '
              db '                       __/ |                                                    '
              db '                      |___/                                                     '
			  db '                                                                                '
			  db '                                                                                '
			  db '                                                                                '
			  db '                           You collected all the coins!                         '
			  db '                                                                                '
			  db '                                      :)                                        '
			  db '                                                                                '
			  db '          Press Enter to start again                    press esc to exit                                                                      '
			  db '                                                                                '
			  db '                                                                                $'
			  
			  
			  
instructions db '       _____           _                   _   _                                '
             db '       \_   \_ __  ___| |_ _ __ _   _  ___| |_(_) ___  _ __  ___                '
             db '        / /\/ `_ \/ __| __| `__| | | |/ __| __| |/ _ \| `_ \/ __|               '
             db '     /\/ /_ | | | \__ \ |_| |  | |_| | (__| |_| | (_) | | | \__ \               '
             db '     \____/ |_| |_|___/\__|_|   \__,_|\___|\__|_|\___/|_| |_|___/               '                                  
			 db '                                                                                '
			 db '   Welcome to The Maze by Roey Moses Rivlin!                                    '
			 db '                                                                                '
			 db '   This is not an ordinary maze. In this maze your goal is not to find the      '
			 db '   exit, rather you will need to collect coins that are spread throughout the   '
			 db '   maze (on the floor). Before you start the game, choose the amount of coins   '
			 db '   you want in the game (max 9). The game is in 3d view, but you can have a     '
			 db '   peek on 2d view. In the 3d view you can see on the ceiling above you the     '
			 db '   current amount of coins represented by squares.                              '
			 db '   It is recommended to run this game through the debugger in order for it      '
			 db '   to run faster.                                                               '
			 db '   You can set the size of the maze (height and width) via the equ in the codev '
			 db '   The keys are:                                                                '
			 db '   v (hold) - to peek 2d view       up/down arrows - to move forward/backward   '
			 db '   g - to generate maze again    left/right arrows - to turn left/right         '
			 db '   esc - to exit the game                                                       '
			 db '                                                                                '
			 db '                     Press <- (left arrow) to go bck to the opening screen      $'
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
	mov bx, [bp+6] ;the orientation of the character
	mov di, [bp+4] ;the location of the character on the screen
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
push di
push ax
push cx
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
pop cx
pop ax
pop di
ret
endp

proc draw_side ;proc that gets 
push bp
mov bp, sp
push di
push ax
	mov ax, [bp+8] ;the side (left or right)
	mov di, [bp+6] ;the location of depth_rectangles
	add di, [bp+4] ;the depth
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
	mov bx, [bp+8] ;the location of depth_rectangles
	mov si, [bp+6] ;the location of mode
	mov cx, [bp+4] ;the location of the character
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
	

		push si
		
		shr si, 2
		add si, [bp+16]
		cmp [byte ptr si], 0
		je not_coin_block_side
		push bx
		push dx
			mov si, bx
			
			push ax
			
			mov ax, dx
			sub ax, 11*2
			mov dl, 11
			div dl
			mov dl, 8*3
			mul dl
			mov bx, ax
			
			pop ax
			
			add bx, 8*2
			cmp ax, -1
			je left_coin_block
			add bx, 8*2
			left_coin_block:
			
			add bx, [bp+18]
			
			push [si - 11*2] ;first border
			push [si] ;second border
			push 0eh
			push [bx]
			push [bx+2]
			push [bx+4]
			push [bx+6]
			push [bx+8]
			push [bx+10]
			push [bx+12]
			push [bx+14]
			call fill_check
			
		pop dx
		pop bx
		
		;;;corrects the outline
		push 0fh
		push [bx - 11*2]
		push [bx - 11*2]
		push [bx - 11*2 + 2]
		push [bx - 11*2 + 10]
		call draw_line
		not_coin_block_side:
	pop si
	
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
		
		push si
			shr si, 2
			add si, [bp+16]
			cmp [byte ptr si], 0
			je not_coin_block_side_front
			push bx
			push dx
			
			mov si, bx
			
			push ax
			
			mov ax, dx
			;sub ax, 11*2
			mov dl, 11
			div dl
			mov dl, 8*3
			mul dl
			;add ax, 8*2*3
			mov bx, ax
			add bx, [bp+18]
			
			pop ax
			
			add bx, 8*2
			cmp ax, -1
			je left_forward_coin_block
			add bx, 8*2
			left_forward_coin_block:
			
			push [si-11*2] ;first border
			push [si] ;second border
			push 0eh
			push [bx]
			push [bx+2]
			push [bx+4]
			push [bx+6]
			push [bx+8]
			push [bx+10]
			push [bx+12]
			push [bx+14]
			call fill_check

			pop dx
			pop bx
			not_coin_block_side_front:
		pop si

		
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
			pop ax	
				
		push si
			shr si, 2
			add si, [bp+16]
			cmp [byte ptr si], 0
			je not_coin_block_side_front_forward
			push bx
			push dx
			
			mov si, bx
			
			push ax
			
			mov ax, dx
			add ax, 11*2
			mov dl, 11
			div dl
			mov dl, 8*3
			mul dl
			mov bx, ax
			add bx, [bp+18]
			
			pop ax
			
			add bx, 8*2
			cmp ax, -1
			je left_front_forward_coin_block
			add bx, 8*2
			left_front_forward_coin_block:
			
			push [si-11*2] ;first border
			push [si] ;second border
			push 0eh
			push [bx]
			push [bx+2]
			push [bx+4]
			push [bx+6]
			push [bx+8]
			push [bx+10]
			push [bx+12]
			push [bx+14]
			call fill_check

			pop dx
			pop bx
			not_coin_block_side_front_forward:
		pop si

				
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
	push ax ;the side (left or right)
	push [bp+8] ;the location of the depth_rectangles
	push dx ;the depth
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
	
	;;checks if there is a coin block 
		push si
		shr si, 2
		add si, [bp+16]
		cmp [byte ptr si], 0
		je not_coin_block
		
		push bx
		push dx
		push ax
		
		;sub bx, [bp+8]
		mov ax, dx
		sub ax, 11*2
		mov dl, 11
		div dl
		mov dl, 8*3
		mul dl
		mov bx, ax
		;sub bx, 24*2
		add bx, [bp+18]
		
		;;fills the floor accoording to the block that is there
		
		push 0eh
		push [bx]
		push [bx+2]
		push [bx+4]
		push [bx+6]
		push [bx+8]
		push [bx+10]
		push [bx+12]
		push [bx+14]
		call fill
		
		pop ax
		pop dx
		pop bx
		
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
ret 16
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
ret 6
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
	mov dx, [bp+4] ;first number
	mov di, [bp+6] ;second number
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
	add ax, height*wid*4
	reset:
	mov [byte ptr si], 0
	inc si
	cmp si, ax
	jne reset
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
	ja top_line_find
	cmp [word ptr si + wid*4], 0
	jne is_connected
	cmp [word ptr si + wid*4 + 2], 0
	jne is_connected
	top_line_find:
	sub cx, wid*4 + wid*4
	cmp cx, wid*4 - wid*4
	jb not_found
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
	mov bx, [bp+6] ;the location of the seed
	mov si, [bp+4] ;the location of mode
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
	mov dx, [bp+4]
	mov ah, 9h
	int 21h
	mov ah, 2 ; new line
	mov dl, 10
	int 21h
	mov dl, 13
	int 21h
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
	mov bx, [bp+6] ;the location of the array of the colors of the walls
	mov di, [bp+4] ;the location of the seed
	add [word ptr bp+6], height*wid*4*2
	mov cl, wid*4
	set_wall_color:
	push [di]
	call random
	pop [di]
	mov dx, [di]
	xor dh, dh
	cmp dx, 0fh
	je set_wall_color
	cmp dx, 0
	je set_wall_color
	cmp dx, 256 - 8	;colors that are simillar to black
	jae set_wall_color
	cmp dx, 17  ;colors that's simillar to black
	je set_wall_color
	cmp dx, 16 ;color that's simillar to black
	je set_wall_color
	cmp dx, 18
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
ret 4
endp

proc draw_coins_amount ;proc that draws yellow squares according to the amount of coins left 
push bp
mov bp, sp
push di
push ax
push cx
	mov cx, [bp+4] ;the amount of coins left
	xor ch, ch
	mov di, 15*320+140
	
	mov al, 0eh
	
	draw_coins:
	;;I don't call the fill proc to save time (of calculations)
	mov [es:di], al
	mov [es:di-1], al
	mov [es:di+1], al
	mov [es:di+2], al
	mov [es:di-2], al
	
	mov [es:di-320], al
	mov [es:di-320+1], al
	mov [es:di-320+2], al
	mov [es:di-320-1], al
	mov [es:di-320-2], al
	
	mov [es:di+320], al
	mov [es:di+320+1], al
	mov [es:di+320+2], al
	mov [es:di+320-1], al
	mov [es:di+320-2], al
	
	mov [es:di+320*2], al
	mov [es:di+320*2+1], al
	mov [es:di+320*2+2], al
	mov [es:di+320*2-1], al
	mov [es:di+320*2-2], al
	
	mov [es:di-320*2], al
	mov [es:di-320*2+1], al
	mov [es:di-320*2+2], al
	mov [es:di-320*2-1], al
	mov [es:di-320*2-2], al
	
	dec cx
	add di, 10
	cmp cx, 0
	je finished_drawing_coins
	jmp draw_coins
	finished_drawing_coins:
pop cx
pop ax
pop di
pop bp
ret 2
endp


proc reset_coin_blocks ;proc that resets the array of the blocks
push bp
mov bp, sp
push si
	mov si, [bp+4] ;the location of blocks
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
jne set_coin ;if the coin block is on another coin block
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

proc maze_wait
push es
push ax
push dx
	mov ax, 40h
	mov es, ax
	mov ax, [es:6Ch]
	
	still_waiting:
	mov dx, [es:6ch]
	sub dx, ax
	cmp dl, 1
	jb still_waiting

pop dx
pop ax
pop es
ret 
endp

proc play_note
push ax
	;activates the speaker
	in al, 61h
	or al, 00000011b
	out 61h, al
	
	
	mov al, 0B6h
	out 43h, al
	
	mov al, 98h
	out 42h, al ; Sending lower byte
	mov al, 0Ah
	out 42h, al ; Sending upper byte
	
	call maze_wait
	
	mov al, 98h
	out 42h, al ; Sending lower byte
	mov al, 07h
	out 42h, al ; Sending upper byte
	
	call maze_wait
	
	;diactivates the speaker
	in al, 61h
	and al, 11111100b
	out 61h, al
pop ax
ret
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
beginning:
mov ax, 0b800h
mov es, ax
mov [byte ptr offset initial_coins_amount], 1
mov [byte ptr offset opening_screen + 22*80 - 3], '1'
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

cmp dl, 1 ;if esc was pressed
jne continue_scanning
jmp exit
continue_scanning:

cmp dl, 17h ;if i was pressed
jne scan
;;;;;;;the instructions
	push offset instructions
	call draw_screen
	
	wait_for_data_instructions:
		
		mov ah, 1
		int 16h
		jz wait_for_data_instructions
		mov dl, ah
		mov ah, 0
		int 16h
		
		cmp dl, 4bh ;if left arrow was pressed
		je beginning
		
		cmp dl, 1 ;if esc was pressed
		jne wait_for_data_instructions
		jmp exit
scan:

cmp dl, 46 ;if c was pressed
jne wait_for_key
cmp [byte ptr offset initial_coins_amount], height*wid - 1 ;if the amount of coins is more than the amount of blocks
je max_coins

cmp [byte ptr offset initial_coins_amount], 9 ;if the amount of coins is 9
je max_coins

inc [byte ptr offset initial_coins_amount]
jmp apply_coins_amount

max_coins:
mov [byte ptr offset initial_coins_amount], 1
jmp apply_coins_amount

apply_coins_amount:
mov al, [offset initial_coins_amount]
add al, 30h
mov [offset opening_screen + 22*80 - 3], al
push offset opening_screen
call draw_screen
jmp wait_for_key

start_the_game:
mov [byte ptr offset opening_screen + 22*80 - 3], '1'
mov al, [byte ptr offset initial_coins_amount]
mov [byte ptr offset coins_amount], al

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
cmp dl, 4dh ;the right arrow
jne right_not_pressed
jmp right_pressed
right_not_pressed:
cmp dl, 4bh ;the left arrow
jne left_not_pressed
jmp left_pressed
left_not_pressed:
cmp dl, 48h ;the up arrow
jne not_forward
jmp forward
not_forward:
cmp dl, 50h ;the down arrow
jne continue_checking_data
jmp backward
continue_checking_data:
cmp dl, 2fh
jne dont_change_view
jmp change_view
dont_change_view:
cmp dl, 1
jne continue_the_game
;;;ESC pressed
mov ah, 0
mov al, 2
int 10h
jmp exit
continue_the_game:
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
push offset colors
push offset seed
call set_colors

;sets the coin blocks
push offset blocks
push offset seed
push [offset initial_coins_amount]
call create_coin_blocks

mov cl, [byte ptr offset initial_coins_amount]
mov [byte ptr offset coins_amount], cl ;resets the current amount of coins


mov cx, 0
mov bx, 1

jmp present

call black
push offset mode
call draw_2d
jmp present

change_view:
call black

;;;applys the changes in 2d (the location of the character and the coin blocks)
push bx
push cx
push offset blocks
call apply_changes

;;;draws the 2d maze
push offset mode
call draw_2d


show_2d:
call maze_wait
in al, 64h
cmp al, 10b
je show_2d ;if there isn't an input
in al, 60h

cmp al, 0afh
jne show_2d ;if it's the release of V

;;;cleans the buffer
mov ah,0ch
mov al,0
int 21h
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
dec [byte ptr offset coins_amount]


call play_note  ;;;plays a note

cmp [byte ptr offset coins_amount], 0
je all_coins_collected
block_is_empty:
mov si, offset mode

;;;;draws the 3d view

call black

push [offset coins_amount]
call draw_coins_amount	

push ax

mov ax, offset depth_coins
push ax
push offset blocks
push offset colors
mov dx, offset depth_rectangles
push bx
push offset orientation ;the orientation
push dx ;the location of the corners of the rectangles
push si ;the location of the maze
push cx ;the location of the character
call draw_3d

pop ax

jmp wait_for_data

all_coins_collected:
	mov ah, 0 ;closes the graphic
	mov al, 2
	int 10h
	
	;;;;ending screen
	mov ax, 0b800h ;opens the textual screen
	mov es, ax
	push offset ending_screen
	call draw_screen
	wait_for_data_ending:
	call delay
	mov ah, 1
	int 16h
	jz wait_for_data_ending
	mov dl, ah
	mov ah, 0
	int 16h
	
	cmp dl, 1
	je exit
	
	cmp dl, 28 ;if enter was pressed
	jne wait_for_data_ending
	jmp beginning
	
	

; --------------------------
	
exit:
	mov ax, 4c00h
	int 21h
END start



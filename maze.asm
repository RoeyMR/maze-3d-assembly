IDEAL
MODEL small
STACK 100h
DATASEG

wid equ 4 ; width - from 1 to 14
height equ 4 ; height - from 1 to 8

cord equ 10
prop equ 2
; --------------------------
; Your variables here
mode db height*wid*4 dup(0) ;2d array that saves the mode of the walls
depth_rectangles dw 0, 0, 319, 0, 0, 199, 319, 199, 80, 50, 240, 50, 80, 150, 240, 150, 120, 75, 200, 75, 120, 125, 200, 125 ;araay that saves the locations of the corners of the rectangles
orientation dw 0-4, wid*4, 4, 0-wid*4
view db 0
; --------------------------
CODESEG


proc black
push di
push ax
	mov di, 0
	here:
	mov ax, 0
	mov [es:di], ax
	add di, 1
	cmp di, 200*320
	jnz here
pop ax
pop di
ret
endp

proc draw_char ;proc that gets the location of the square that the character is on and draws the character in that location on the screen (used in 2d view)
push bp
mov bp, sp
push di
push ax
	mov di, [bp+4]
	sub di, 320*10
	add di, 10
	mov ax, 4
	mov [es:di], ax
	mov [es: di - 1], ax
	mov [es: di + 1], ax
	mov [es:di + 320], ax
	mov [es: di + 320 + 1], ax
	mov [es:di + 320 - 1], ax
	mov [es:di - 320], ax
	mov [es:di - 320 + 1], ax
	mov [es:di - 320 - 1], ax
pop ax
pop di
pop bp
ret 2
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
	mov ax, 2h
	line:
		mov [es:di], ax
		inc di
		cmp di, cx
		jne line
		add di, 20*320 - (320 - 20 - 20 - (14 - wid)*20)
		add cx, 20*320
		cmp cx, (200-20) * 320 + (320 - 20 - (14 - wid)*20)
		jbe line
	mov di, 20*320*(8 - height + 1) + 20
	mov cx, (200-20)*320 + 20
	mov ax, 2h
	column:
		mov [es:di], ax
		add di, 320
		cmp di, cx
		jne column
		add di, 20 - (200 - 20 - (8 - height + 1)*20)*320
		add cx, 20
		cmp cx, (200-20)*320 + (320 - 20 - (14 - wid)*20)
		jbe column
	mov di, (200-20)*320+40
	mov ax, 0
	mov cx, (200-20)*320+20
	delete:
	mov [es:di], ax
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

proc draw_3d ;proc that gets the location of the character, the location of the array of the maze, the orientation and the location of the corners of the rectanglesdraws a 3d presentation of the maze
push bp
mov bp, sp
push si
push cx
push dx
push bx
push ax
	mov bx, [bp+8]
	mov si, [bp+6]
	mov cx, [bp+4]
	add si, cx
	add si, [bp+12] ;the orientation
	mov dx, 0
	push bx
	push dx
	call draw_rect
	push si
	check_barrier:
	add dx, 8*2
	push bx
	push dx
	call draw_rect
	
	;draws the diagonals
	
	push bx
	add bx, dx
	push [bx]
	push [bx - 8*2]
	push [bx + 2]
	push [bx - 8*2 + 2]
	call draw_line
	
	push [bx - 8*2 + 4]
	push [bx + 4]
	push [bx - 8*2 + 6]
	push [bx + 6]
	call draw_line
	
	push [bx + 8]
	push [bx - 8*2 + 8]
	push [bx + 10]
	push [bx - 8*2 + 10]
	call draw_line
	
	push [bx - 8*2 + 12]
	push [bx + 12]
	push [bx - 8*2 + 14]
	push [bx + 14]
	call draw_line
	
	pop bx
	
	pop si
	push si
	cmp [byte ptr si], 0
	je closed
	add si, [bp+10]
	cmp dx, 8*2*2
	jne check_barrier
	closed:
	pop si
pop ax
pop bx
pop dx
pop cx
pop si
pop bp
ret 10
endp

proc draw_2d ;proc that gets the location of the character and the location of the array of the maze and draws a 2d presentation of the maze
push bp
mov bp, sp
push cx
push si
push di
push dx
push ax
	mov si, [bp+6]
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
		mov ax, 0
		right_del:
			mov [es:di], ax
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
		mov ax, 0
		down_del:
			mov [es:di], ax
			inc di
			cmp di, dx
		jne down_del
		pop di
	
	d_not_open:
	cmp cx, [bp+4]
	jne dont_draw_char
	push di
	call draw_char
	dont_draw_char:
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
ret 4
endp

proc fill ;proc that gets the x and y cordinates of 4 corners and a color and fills that shape with the color
push bp
mov bp, sp
push dx
push di
push si
push bx
push ax
push cx
	mov dx, [bp+4] ;first y cordinate of the first line
	mov bx, [bp+6] ;first y cordinate of the second line
	mov di, [bp+8] ;first x cordinate of the first line
	mov si, [bp+10] ;first x cordinate of the second line
	
	push [bp+12]
	push dx
	call calculate_length
	pop bx
	mov cx, 0
	fill_for_loop:
		push si
		push di
		push bx
		push dx
		call draw_line
		
		inc di
		mov ax, 30
	
	
pop cx
pop ax
pop bx
pop si
pop di
pop dx
pop bp
ret
endp

proc bigger ;proc that gets 2 numbers and returns them from the bigger to the smaller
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
	mov [bp+4], dx ;the bigger number
	mov [bp+6], di ;the smaller number
pop di
pop dx
pop bp
ret
endp
	
proc convert ;proc that gets x and y cordinates and returns location on the screen according to those cordinates
push bp
mov bp, sp
push di 
push dx
push ax 
	mov di, [bp+4] ;x cordinate
	mov dx, [bp+6] ;y cordinate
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

proc calculate_length ;proc that gets 2 cordinates (both x or both y) and returns the length of a straight line
push bp
mov bp, sp
push dx
push di
	mov dx, [bp+6] ;first cordinate
	mov di, [bp+4] ;second cordinate
	cmp dx, di
	jna len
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
	mov dx, [bp+4] ;contains the first y cordinate
	mov bx, [bp+6] ;contains the second y cordinate
	mov di, [bp+8] ;contains the first x cordinate
	mov si, [bp+10] ;contains the second x cordinate

		mov cx, 0
		sub [bp+6], dx
		sub [bp+10], di
		
		push dx
		push bx
		call calculate_length
		pop bx
		push di
		push si
		call calculate_length
		pop si
				
		cmp bx, si
		ja y_bigger
		jmp for_loop
		y_bigger:
		mov si, bx

	
	for_loop:
			push dx ;y cordinate
			push di ;x cordinate
			call convert
			pop di
			mov ax, 2
			mov [es:di], ax
		inc cx
		
		mov ax, [bp+10]
		cmp ax, 0
		jl negetive_delta_x
		
		mul cx
		div si
		mov di, [bp+8]
		add di, ax
		jmp calculate_y
		negetive_delta_x:
		imul cx
		idiv si 
		mov di, [bp+8]
		add di, ax
		
		calculate_y:
		mov ax, [bp+6]
		cmp ax, 0
		jl negetive_delta_y
		
		
		mul cx	
		div si
		mov dx, [bp+4]
		add dx, ax
		
		cmp cx, si
		jbe for_loop
		jmp finish_proc
		negetive_delta_y:
		imul cx
		idiv si
		mov dx, [bp+4]
		add dx, ax
		
		cmp cx, si
		jbe for_loop
		finish_proc:
pop cx
pop ax	
pop si
pop bx
pop dx
pop di
pop bp
ret 8
endp


proc draw_rect
push bp
mov bp, sp
push si
push dx
	mov si, [bp+6]
	mov dx, [bp+4]
	add si, dx
	push [si + 4] ;second x cordinate
	push [si] ;first x cordinate
	push [si + 6] ;second y cordinate
	push [si + 2] ;first y cordinate
	call draw_line
	
	push [si + 12]
	push [si + 4]
	push [si + 14]
	push [si + 6]
	call draw_line
	
	push [si + 12]
	push [si + 8]
	push [si + 14]
	push [si + 10]
	call draw_line
	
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

proc find ;proc that finds the closest closed wall to the entrance
push bp
mov bp, sp
push cx
push si
push ax
push dx
push bx
	mov si, [bp+4]
	;;;;;generates a random line
	generate_again:
		push es
		mov ax, 40h
		mov es, ax
		mov ax, [es:6Ch]
		and ax, 111b
		pop es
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
	mov [bp+4], cx
pop bx
pop dx
pop ax
pop si
pop cx
pop bp
ret
endp

	

proc generate ;proc that gets the location of the array of the walls, and earses random walls in the maze in the direction of the exit
push bp
mov bp, sp
push ax
push cx
push dx
push si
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
	push si
	call find
	pop cx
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
	call delay
	push es
	mov ax, 40h
	mov es, ax
	mov ax, [es:6Ch]
	pop es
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
pop si
pop dx
pop cx
pop ax
pop bp
ret 2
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
mov ax, 0a000h
mov es, ax
mov ax, 13h
int 10h
call black
mov si, offset mode
push si
call generate
mov cx, 0
mov bx, 1
jmp present

wait_for_data:

call delay
mov ah, 1
int 16h
je wait_for_data
mov dl, ah
mov ah, 0
int 16h
cmp dl, 20h
je right_pressed
cmp dl, 1eh
je left_pressed
cmp dl, 11h
je forward
cmp dl, 1fh
je backward

cmp dl, 10h
jne wait_for_data
inc [byte ptr offset view]
cmp [byte ptr offset view], 2
jne _2d
mov [byte ptr offset view], 0
_2d:
jmp present

right_pressed:
inc bx
cmp bx, 4
jne present
mov bx, 0
jmp present

left_pressed:
dec bx
cmp bx, 0
jge present
mov bx, 3
jmp present

forward:
mov si, offset mode
add si, cx
add si, bx
cmp [byte ptr si], 0
je wait_for_data
shl bx, 1
add cx, [offset orientation + bx]
shr bx, 1
jmp present

backward:
mov si, offset mode
add si, 4
sub si, bx

cmp [byte ptr si], 0
je wait_for_data
shl bx, 1
sub cx, [offset orientation + bx]
shr bx, 1
present:
call black
mov si, offset mode
cmp [byte ptr offset view], 1
jne present_3d
push si
push cx
call draw_2d
jmp wait_for_data
present_3d:
mov dx, offset depth_rectangles
push bx
shl bx, 1
push [offset orientation + bx] ;the orientation
shr bx, 1
push dx ;the location of the corners of the rectangles
push si ;the location of the maze
push cx ;the location of the character
call draw_3d
jmp wait_for_data
; --------------------------
	
exit:
	mov ax, 4c00h
	int 21h
END start



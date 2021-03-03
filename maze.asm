IDEAL
MODEL small
STACK 100h
DATASEG
; --------------------------
; Your variables here
mode db 8*14*4 dup(0) ;3d array that saves the mode of the walls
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

proc outline ;proc that draws the outlines of the maze
push bp
mov bp, sp
push di
push ax
push cx
push si
	mov si, [bp+4]
	mov di, 20*320 + 20
	mov cx, 20*320 + (320 - 20)
	mov ax, 2h
	looop:
		mov [es:di], ax
		inc di
		cmp di, cx
		jne looop
		add di, 20*320 - (320 - 20*2)
		add cx, 20*320
		cmp cx, (200-20) * 320 + (320 - 20)
		jbe looop
	mov di, 20*320 + 20
	mov cx, (200-20)*320 + 20
	mov ax, 2h
	line:
		mov [es:di], ax
		add di, 320
		cmp di, cx
		jne line
		add di, 20 - (200 - 20*2)*320
		add cx, 20
		cmp cx, (200-20)*320 + (320 - 20)
		jbe line
	mov di, (200-20)*320+40
	mov ax, 0
	mov cx, (200-20)*320+20
	delete:
	mov [es:di], ax
	dec di
	cmp di, cx
	jae delete
	mov [byte ptr si + 3], 1
pop si
pop cx
pop ax
pop di
pop bp
ret 2
endp

proc find ;proc that finds the closest closed wall to the entrance
push bp
mov bp, sp
push cx
push di
push si
push ax
push dx
push bx
	mov ax, [bp+6]
	mov si, [bp+4]
	
	mov dl, 14*4
	div dl
	mov cx, 0
	mov cl, al
	;;;;;generates a random line
	generat_again:
		push es
		mov ax, 40h
		mov es, ax
		mov ax, [es:6Ch]
		and ax, 111b
		;and ax, 0111b
		;mov dx, ax
		;mov ax, [es:6Ch]
		;and ax, 1b
		pop es
	;add ax, dx
	;cmp ax, cx ;checks if the generated line is above the route
	;ja generat_again
	mov cx, 0
	mov dx, 0
	mov di, (200-20)*320+20
	calculate_line:
		cmp dx, ax
	je continue
	inc dx
	sub di, 320*20
	add cx, 14*4
	jmp calculate_line
	continue:	
	mov bx, 0
	search:
	push si	
	add si, cx
	
	
	;mov ax, 4
	;mov [es:di - 10*320+10], ax
	;call delay
	;call delay
	;call delay
	;mov ax, 0
	;mov [es:di -10*320+10], ax
	
	
	;;;;checks if the square is not opened yet
	cmp [word ptr si], 0
	jne not_found
	cmp [word ptr si + 2], 0
	jne not_found
	
	;;;checks if the square can be connected to the route
	mov ax, cx
	mov dl, 14*4
	div dl
	sub cx, 4
	sub di, 20
	cmp ah, 0
	je left_row_find
	cmp [word ptr si - 4], 0
	jne is_connected
	cmp [word ptr si - 4 + 2], 0
	jne is_connected
	left_row_find:
	add cx, 4 + 4
	add di, 20 + 20
	cmp ah, 13*4
	je right_row_find
	cmp [word ptr si + 4], 0
	jne is_connected
	cmp [word ptr si + 4 + 2], 0
	jne is_connected
	right_row_find:
	add cx, 14*4 - 4
	sub di, 320*20 + 20
	cmp cx, 7*14*4 - 14*4
	jae top_line_find
	cmp [word ptr si + 14*4], 0
	jne is_connected
	cmp [word ptr si + 14*4 + 2], 0
	jne is_connected
	top_line_find:
	sub cx, 14*4 + 14*4
	add di, 320*20 + 320*20
	cmp cx, 14*4 - 14*4
	jbe not_found
	cmp [word ptr si - 14*4], 0
	jne is_connected
	cmp [word ptr si - 14*4 + 2], 0
	jne is_connected
	add cx, 14*4
	sub di, 320*20
	jmp not_found
	
	is_connected:
	;sub di, 20
	;sub cx, 4
	pop si
	jmp end_of_searching
	not_found:
	;;;checks if it needs to move to the next line
	add cx, 4
	mov ax, cx
	mov dl, 14*4
	div dl
	cmp ah, 0
	je next_line
	;;;;;;;
	add di, 20
	pop si
	jmp search
	next_line:
	cmp bx, 8
	je end_of_maze
	inc bx
	mov ax, cx
	mov dl, 14*4
	div dl
	cmp al, 8
	je move_to_bottom
	sub di, 320*20 + (320-20-20-20)
	pop si
	jmp search
	
	move_to_bottom:
	mov di, (200-20)*320+20
	mov cx, 0
	pop si
	jmp search
	
	end_of_maze:
	pop si
	mov cx, 1
	jmp end_of_searching
	
	end_of_searching:
	mov [bp+6], cx
	mov [bp+4], di
pop bx
pop dx
pop ax
pop si
pop di
pop cx
pop bp
ret
endp

	

proc generate ;proc that gets the location of the array of the walls, and earses random walls in the maze in the direction of the exit
push bp
mov bp, sp
push di
push ax
push cx
push dx
push si
	mov si, [bp+4]
	mov cx, 0
	mov di, (200-20)*320+20
	push si
	jmp rand
	check: ;checks if there is no more options to go (if it's stuck)
	mov ax, cx
	mov dl, 14*4
	div dl
	cmp ah, 0
	je left_row
	cmp [word ptr si - 4], 0
	jne left_row
	cmp [word ptr si - 4+2], 0
	je rand
	left_row:
	cmp ah, 13*4
	je right_row
	cmp [word ptr si + 4], 0
	jne right_row
	cmp [word ptr si + 4+2], 0
	je rand
	right_row:
	cmp cx, 7*14*4
	jae top_line
	cmp [word ptr si + 14*4], 0
	jne top_line
	cmp [word ptr si + 14*4+2], 0
	je rand
	top_line:
	cmp cx, 14*4
	jbe bottom_line
	cmp [word ptr si - 14*4], 0
	jne bottom_line
	cmp [word ptr si - 14*4+2], 0
	je rand
	bottom_line:
	mov si, [bp+4]
	push cx
	push si
	call find
	pop di
	pop cx
	cmp cx, 1
	jne not_the_end
	jmp final_open
	not_the_end:
	;jmp connect_routes
	;;;connects the routes

;	mov ax, 0
;	mov dx, di
;	sub dx, 320*20	
;	mov ax, 0
;	push di
;	connect_routes:
;		mov [es:di], ax
;		sub di, 320
;		cmp di, dx
;	jne connect_routes
;	pop di
;	add si, cx
;	mov [byte ptr si], 1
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
	connect_routes:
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
		mov dl, 14*4
		div dl
		cmp ah, 0
		je rand
		;;;;;;;;;;;;;;;;
		;;;;;;;;;;;;;;;;checks that the block that's going to be next does'nt have removed walls 
		;push si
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
		mov dx, di
		sub dx, 320*20	
		mov ax, 0
		push di
		left_del:
			mov [es:di], ax
			sub di, 320
			cmp di, dx
		jne left_del
		pop di
		sub di, 20
		jmp done
		
	right:
		;;;;;;;;checks that the wall that's going to be removed isn't on the right row
		mov ax, cx
		mov dl, 14*4
		div dl
		cmp ah, 13*4
		je rand
		;jne not_final_open
		;jmp final_open
		;;;;;;;;;;;;;;
		;;;;;;;;checks that the block that's going to be next does'nt have removed walls 
		;not_final_open:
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
		add di, 20
		jmp done
		
	up:
		;;;;;;checks that the wall that's going to be removed isn't on the top line
		cmp cx, 7*14*4
		jb good_2
		jmp rand
		good_2:
		;;;;;;;;;;;;;;;
		;;;;;;;;;;checks that the block that's going to be next does'nt have removed walls 
		cmp [word ptr si + 14*4], 0
		jne back_u
		cmp [word ptr si + 14*4+2], 0
		je open_u
		back_u:
		jmp check
		;;;;;;;;;;;;
		open_u:
		mov [byte ptr si + 1], 1
		mov [byte ptr si + 14*4 + 3], 1
		
		add cx, 14*4
		push di
		sub di, 320*20
		mov dx, di
		add dx, 20
		mov ax, 0
		up_del:
			mov [es:di], ax
			inc di
			cmp di, dx
		jne up_del
		pop di
		sub di, 320*20
		jmp done
	
	down:
		;;;;;checks that the wall that's going to be removed isn't on the left row
		cmp cx, 14*4
		ja good
		jmp rand
		good:
		;;;;;;;;;;;;;;
		;;;;;;;;;;;checks that the block that's going to be next does'nt have removed walls 
		cmp [word ptr si - 14*4], 0
		jne back_d
		cmp [word ptr si -14*4+2], 0
		je open_d
		back_d:
		jmp check
		;;;;;;;;;;;;;;;;;;
		open_d:
		mov [byte ptr si + 3], 1
		mov [byte ptr si - 14*4 + 1], 1									
		
		sub cx, 14*4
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
		add di, 320*20
	done:
	jmp rand
	final_open:
	;	mov [byte ptr si + 2], 1
	;	mov [byte ptr si  + 4], 1
	;	push di
	;	add di, 20
	;	mov dx, di
	;	sub dx, 320*20
	;	mov ax, 0
	;	final_del:
	;		mov [es:di], ax
	;		sub di, 320
	;		cmp di, dx
	;	jne final_del
	;	pop di
		pop si
pop si
pop dx
pop cx
pop ax
pop di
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
call outline
push si
call generate
; --------------------------
	
exit:
	mov ax, 4c00h
	int 21h
END start



IDEAL
MODEL small
STACK 100h
DATASEG
; --------------------------
; Your variables here
;menue db '                                                                      ',13,10
;	  db '                                                                      ',13,10
;	  db '                                                                      ',13,10
;	  db '                                                                      ',13,10
;	  db '     ;;;;;;;;;                                                        ',13,10
;	  db '     ;;;;;;;;;                                                        ',13,10
;	  db '        ;;                                                            ',13,10
;	  db '        ;;                                                            ',13,10
;	  db '        ;;                                                            ',13,10
;	  db '        ;;                                                            ',13,10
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
	mov ax, 0
	mov [es:di], ax
	add di, 1
	cmp di, 200*320
	jnz here
pop ax
pop di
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
		cmp cx, 0ff0h
		jne time2
	cmp ax, 0fffh
	jne time
pop cx
pop ax
ret
endp


proc line ;proc that places a random wall of the maze near a wall
push bp
mov bp, sp
push ax
push di
push cx
push dx
push si
	mov di, [bp+4]
	mov si, di
rand:
	push es
	mov ax, 40h
	mov es, ax
	mov ax, [es:6Ch]
	
	pop es
	
	and ax, 011b
	mov dx, ax
	mov ax,  2h
	mov cx, 0	
	mov di, si
check:
	cmp dx, 0
	je left
	cmp dx, 1
	je right
	cmp dx, 2
	je up
	cmp dx, 3
	je down
	
	left:

		sub di, 1
		cmp [byte ptr es:di], 2
		je rand
		;mov ax, di
		;div byte ptr 320
		;cmp ah, 0
		;je rand
		jmp draw
	
	right:
		add di, 1
		cmp [byte ptr es:di], 2
		je rand
		;mov ax, di
		;add ax, 2
		;div byte ptr 320
		;cmp ah, 0
		;je rand
		jmp draw
		
		
	up:	
		sub di, 320
		cmp [byte ptr es:di], 2
		je rand
		;cmp di, 320
		;jb rand
		jmp draw
		
	down:
		add di, 320
		cmp [byte ptr es:di], 2
		je rand
		;cmp di, 200*320
		;jbe draw
		jmp rand
	draw:
		;cmp cx, 9
		;jae done
		mov ax,  2h
		mov [es:di], ax
		mov si, di
		inc cx
		cmp cx, 9
		jne check
		;done:
	mov [bp+4], di
pop si
pop dx
pop cx
pop di
pop ax
pop bp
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
mov di, 100*320 + 160
mov cx, 0
drawing:
	push di
	call line
	;call delay
	pop di
	inc cx
	cmp cx, 200
	jne drawing
; --------------------------
	
exit:
	mov ax, 4c00h
	int 21h
END start



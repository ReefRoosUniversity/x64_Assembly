%define tau 0x40c90fdb
%define pi  0x40490fdb
%define half_pi 0x3fc90fdb
%define half_pi3 0x4096cbe4
;;;;;;;;;;;;;;;;;;;;;
; Not sure but is needed
; 32-BIT
; ECX: Angle
; EAX: output
;;;;;;;;;;;;;;;;;;;;;
wrapAngle:
	push rbp
	mov rbp, rsp

	mov edx, tau
	movd xmm0, ecx
	movd xmm1, edx
	divss xmm0,xmm1
	roundss xmm0, xmm0, 9 
	movd xmm1, edx
	mulss xmm0, xmm1
	movd xmm2, ecx
	
	subss xmm2, xmm0
	pslld  xmm0, 1
	psrld  xmm0, 1

	movss xmm0, xmm2
	movd eax, xmm0

	mov  rsp, rbp
    pop  rbp
    ret

;https://github.com/g-truc/glm/blob/master/glm/gtx/fast_trigonometry.inl
;;;;;;;;;;;;;;;;;;;
; RCX: angle
; RAX: out
;;;;;;;;;;;;;;;;;;;
cos_52s:
	push rbp
	mov  rbp, rsp
	sub rsp, 4

	movd xmm0, ecx
	mulss xmm0,xmm0
	movd [rsp], xmm0 ;angle^2
	mov edx,__?float32?__(-0.0012712095)
	movd xmm1, edx
	mulss xmm0,xmm1
	mov edx, __?float32?__(0.0414877472)
	movd xmm1, edx
	addss xmm0,xmm1
	movd xmm3, [rsp]
	mulss xmm0, xmm3
	mov edx, __?float32?__(-0.4999124376)
	movd xmm1, edx
	addss xmm0,xmm1
	mulss xmm0,xmm3
	mov edx, __?float32?__(0.9999932946)
	movd xmm1, edx
	addss xmm0,xmm1

	movd eax, xmm0
	add rsp, 4
	mov rsp, rbp
    pop rbp
    ret

;;;;;;;;;;;;;;;;;;;;;;
; ECX: Angle In
; EAX: out
;;;;;;;;;;;;;;;;;;;;;;
cos:
	push rbp
	mov  rbp, rsp
	sub rsp, 4
	
	call wrapAngle
	mov [rsp], eax
	
	mov edx, half_pi
	movd xmm1, edx
	comiss xmm0,xmm1
	jae .lower_than_half_pi
	
	mov ecx, dword [rsp]
	call cos_52s
	jmp .out
	.lower_than_half_pi:
	
	mov edx, pi
	movd xmm1, edx
	comiss xmm0,xmm1
	jae .lower_than_pi

	mov ecx, dword [rsp]
	movd xmm2, ecx
	subss xmm1,xmm2
	movd ecx, xmm1
	call cos_52s
	mov r8d, 0xbf800000
	movd xmm1, r8d
	movd xmm0, eax
	mulss xmm0, xmm1
	movd eax, xmm0
	jmp .out
	
	.lower_than_pi:
	mov edx, half_pi3
	movd xmm1, edx
	comiss xmm0,xmm1
	jae .lower_than_3_half_pi
	
	mov ecx, dword [rsp]
	movd xmm0, ecx
	mov edx, pi
	movd xmm1, edx
	subss xmm0,xmm1
	movd ecx, xmm0
	call cos_52s
	mov r8d, 0xbf800000
	movd xmm1, r8d
	movd xmm0, eax
	mulss xmm0, xmm1
	movd eax, xmm0
	jmp .out	
	.lower_than_3_half_pi:
	mov edx, tau
	movd xmm1, edx
	movd xmm0,[rsp]
	subss xmm1, xmm0
	movd ecx, xmm1
	call cos_52s
	.out:
	add rsp, 4
	mov  rsp, rbp
    pop  rbp
    ret

;;;;;;;;;;;;;;;;;;;;;;;;;;;
; ECX: rad in
; eax: out
;;;;;;;;;;;;;;;;;;;;;;;;;;;
sin:
	push rbp
	mov  rbp, rsp

	mov edx, half_pi
	movd xmm0, edx
	movd xmm1, ecx
	subss xmm0,xmm1
	movd ecx, xmm0
	call cos

	mov  rsp, rbp
    pop  rbp
    ret

;;;;;;;;;;;;;;;;;;;;;;;;;
; _Accurate_ until past ~half pi
; ECX: rad in
; EAX: out
;;;;;;;;;;;;;;;;;;;;;;;;
tan:
	push rbp
	mov rbp, rsp 
	;;;;;;;;;;;;;;;;;;;;;
	; xmm0: resultant 
	; xmm1: rad in
	; xmm2-5: volitile 
	;;;;;;;;;;;;;;;;;;;;;
	;return x + (x * x * x * T(0.3333333333)) + (x * x * x * x * x * T(0.1333333333333)) + (x * x * x * x * x * x * x * T(0.0539682539));
	movd xmm0, ecx
	movd xmm1, ecx
	xor al, al
	.lop1:
	mulss xmm0,xmm1
	inc al,
	cmp al, 3
	jnae .lop1
	mov edx, __?float32?__(0.3333333333)
	movd xmm2, edx
	mulss xmm0,xmm2
	addss xmm0, xmm1 
	;x + (x * x * x * T(0.3333333333))

	movd xmm2, ecx
	xor al, al
	.lop2:
		mulss xmm2,xmm1
		inc al,
		cmp al, 5
		jnae .lop2
	mov edx, __?float32?__(0.1333333333333)
	movd xmm3, edx
	mulss xmm2, xmm3
	addss xmm0,xmm2 
	;+ (x * x * x * x * x * T(0.1333333333333))
	movd xmm2, ecx
	or al, al
	.lop3:
		mulss xmm2,xmm1
		inc al,
		cmp al, 6
		jnae .lop3
	mov edx, __?float32?__(0.0539682539)
	movd xmm3, edx
	mulss xmm2, xmm3
	addss xmm0,xmm2 
	;+ (x * x * x * x * x * x * x * T(0.0539682539))
	movd eax, xmm0
	mov rsp, rbp
	pop rbp
	ret
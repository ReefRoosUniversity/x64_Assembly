;;;;;;;;;;;;;;;;;;;;;;;
; add Vec3 to Projection Matrix
; RCX: Matrix ADDR
; RDX: Vec4   ADDR
;;;;;;;;;;;;;;;;;;;;;;;
mat4_translate:
    push rbp

    movd xmm0, dword [rcx+12*4]
    movd xmm1, dword [rdx]
    addps xmm0,xmm1
    movd dword [rcx+12*4], xmm0

    movd xmm0, dword [rcx+13*4]
    movd xmm1, dword [rdx+4]
    addps xmm0,xmm1
    movd dword [rcx+13*4], xmm0

    movd xmm0, dword [rcx+14*4]
    movd xmm1, dword [rdx+8]
    addps xmm0,xmm1
    movd dword [rcx+14*4], xmm0

    pop rbp
    ret

;;;;;;;;;;;;;;;;;;;;;;;
; https://github.com/g-truc/glm/blob/master/glm/ext/matrix_transform.inl
; rotate mat4_rotation
; RCX: Matrix ADDR
; EDX: Radian VAL
; R8: Vec Dir
;;;;;;;;;;;;;;;;;;;;;;;
;BUG WHEN ROTATION IS EQUAL TO 0
mat4_rotation:
	push r12	
	mov r12, r8
	push rbp 
    mov rbp, rsp
    sub rsp, 256
	
    mov qword [rsp], rcx
    mov dword [rsp+8], edx

	mov ecx, edx
    call cos
    mov dword [rsp+12], eax
	mov ecx, dword[rsp+8]
    call sin
    mov dword [rsp+16], eax

    ;Clone vec dir to stack
    mov r9d,dword [r12+0]
    mov dword [rsp+20], r9d
    mov r9d,dword [r12+4]
    mov dword [rsp+24], r9d
    mov r9d,dword [r12+8]
    mov dword [rsp+28], r9d

    lea rcx, [rsp+20]
    call vec3_normalize

    ;Clone vec dir to stack
    mov r9d,dword [rsp+20]
    mov dword [rsp+32], r9d
    mov r9d,dword [rsp+24]
    mov dword [rsp+36], r9d
    mov r9d,dword [rsp+28]
    mov dword [rsp+40], r9d

    mov ecx, 0x3f800000
    movd xmm0, ecx
    movd xmm1, dword [rsp+12]
    subss xmm0, xmm1
    movd edx, xmm0

    lea rcx, [rsp+32]
    call vec3_scalar_fmul

    ; ADDR   | Description    | Type       | Total bytes  |
    ;--------|----------------|------------|--------------|
    ; RSP+0  | MAT ADDR       | QWORD      | 8 Bytes      | yes
    ; RSP+8  | Rotation angle | DWORD      | 4 Bytes      | yes
    ; RSP+12 | Cos of angle   | DWORD      | 4 Bytes      | yes
    ; RSP+16 | Sin of angle   | DWORD      | 4 Bytes      |
    ; RSP+20 | Axis           | 3 DWORD    | 12 Bytes     | close enough
    ; RSP+32 | Magic(temp)    | 3 DWORD    | 12 Bytes     | yes
    ; RSP+44 | Rotation Mat   | 16 DWORD   | 64 Bytes     |
    ; RSP+108| Matric clone   | 16 DOWRD   | 64 Bytes     |
    ; RSP+172| Temp vec4      | 4 DWORD	   | 16 Bytes     |
    ; ??????????????????????????
    ; Profit 

    ;Rotate[0][0](0*4) = c + temp[0] * axis[0];
	movd xmm1, dword [rsp+20]
	movd xmm0, dword [rsp+32]
	mulss xmm0, xmm1 
	movd xmm1, dword [rsp+12]
	addss xmm0, xmm1 
	movd [rsp+44], xmm0

    ; ;Rotate[0][1](4*4) = temp[0] * axis[1] + s * axis[2];
	movd xmm0, [rsp+32]
	movd xmm1, [rsp+24]
	mulss xmm0,xmm1
	movd xmm1, [rsp+16]
	movd xmm2, [rsp+28]
	mulss xmm1, xmm2
	addss xmm0,xmm1
	movd [rsp+48],xmm0
	
	; ;Rotate[0][2](8*4) = temp[0] * axis[2] - s * axis[1];
	movd xmm0, [rsp+32]
	movd xmm1, [rsp+28]
	mulss xmm0,xmm1
	movd xmm1, [rsp+16]
	movd xmm2, [rsp+24]
	mulss xmm1, xmm2
	subss xmm0,xmm1
	
	movd [rsp+52],xmm0
    ; ;Rotate[1][0](1*4) = temp[1] * axis[0] - s * axis[2];
	movd xmm0, [rsp+36]
	movd xmm1, [rsp+20]
	mulss xmm0,xmm1
	movd xmm1, [rsp+16]
	movd xmm2, [rsp+28]
	mulss xmm1, xmm2
	subss xmm0,xmm1
	
	movd [rsp+60],xmm0
	
    ;Rotate[1][1](5*4) = c + temp[1] * axis[1]; 
	movd xmm0, dword [rsp+24]
	movd xmm1, dword [rsp+36]
	mulss xmm0, xmm1 
	movd xmm1, dword [rsp+12]
	addss xmm0, xmm1 
	movd [rsp+64], xmm0
	
    ; ;Rotate[1][2](9*4) = temp[1] * axis[2] + s * axis[0];
	;ERR
    movd xmm0, [rsp+36]
	movd xmm1, [rsp+28]
	mulss xmm0,xmm1
	movd xmm1, [rsp+16]
	movd xmm2, [rsp+20]
	mulss xmm1,xmm2
	addss xmm0,xmm1
	movd [rsp+68],xmm0

    ;Rotate[2][0](2*4) = temp[2] * axis[0] + s * axis[1];
    movd xmm0,[rsp+40]
	movd xmm1,[rsp+20]
	mulss xmm0,xmm1
	movd xmm1,[rsp+16]
	movd xmm2,[rsp+24]
	mulss xmm1,xmm2
	addss xmm0,xmm1
	movd [rsp+76], xmm0
	;Rotate[2][1](6*4) = temp[2] * axis[1] - s * axis[0];
	movd xmm0,[rsp+40]
	movd xmm1,[rsp+24]
	mulss xmm0,xmm1
	movd xmm1,[rsp+16]
	movd xmm2,[rsp+20]
	mulss xmm1,xmm2
	subss xmm0,xmm1
	movd [rsp+90], xmm0
    ;Rotate[2][2](12*4) = c + temp[2] * axis[2];
	movd xmm0, [rsp+40]
	movd xmm1, [rsp+28]
	mulss xmm0,xmm1
	movd xmm1, [rsp+12]
	addss xmm0,xmm1
	movd [rsp+84],xmm0

	;Result[0] = m[0] * Rotate[0][0] + m[1] * Rotate[0][1] + m[2] * Rotate[0][2];
	mov rcx, qword [rsp] 
	mov edx, dword [rsp+44]
	lea r8, [rsp+108]
	call vec4_scalar_fmul_ADDR

	mov rcx, qword [rsp]
	add rcx, 16
	mov edx, dword [rsp+48]
	lea r8, [rsp+172]
	call vec4_scalar_fmul_ADDR

	lea rcx, [rsp+108]
	lea rdx, [rsp+172]
	lea r8,  [rsp+108]
	call vec4_fadd_ADDR

	mov rcx, qword [rsp]
	add rcx, 32
	mov edx, dword [rsp+52]
	lea r8, [rsp+172]
	call vec4_scalar_fmul_ADDR

	lea rcx, [rsp+108]
	lea rdx, [rsp+172]
	lea r8,  [rsp+108]
	call vec4_fadd_ADDR

	;Result[1] = m[0] * Rotate[1][0] + m[1] * Rotate[1][1] + m[2] * Rotate[1][2];
	mov rcx, qword [rsp] 
	mov edx, dword [rsp+60]
	lea r8, [rsp+124]
	call vec4_scalar_fmul_ADDR

	mov rcx, qword [rsp]
	add rcx, 16
	mov edx, dword [rsp+64]
	lea r8, [rsp+172]
	call vec4_scalar_fmul_ADDR

	lea rcx, [rsp+124]
	lea rdx, [rsp+172]
	lea r8,  [rsp+124]
	call vec4_fadd_ADDR

	mov rcx, qword [rsp]
	add rcx, 32
	mov edx, dword [rsp+68]
	lea r8, [rsp+172]
	call vec4_scalar_fmul_ADDR

	lea rcx, [rsp+124]
	lea rdx, [rsp+172]
	lea r8,  [rsp+124]
	call vec4_fadd_ADDR

	;Result[2] = m[0] * Rotate[2][0] + m[1] * Rotate[2][1] + m[2] * Rotate[2][2];
	mov rcx, qword [rsp] 
	mov edx, dword [rsp+76]
	lea r8, [rsp+140]
	call vec4_scalar_fmul_ADDR

	mov rcx, qword [rsp]
	add rcx, 16
	mov edx, dword [rsp+80]
	lea r8, [rsp+172]
	call vec4_scalar_fmul_ADDR

	lea rcx, [rsp+140]
	lea rdx, [rsp+172]
	lea r8,  [rsp+140]
	call vec4_fadd_ADDR

	mov rcx, qword [rsp]
	add rcx, 32
	mov edx, dword [rsp+84]
	lea r8, [rsp+172]
	call vec4_scalar_fmul_ADDR

	lea rcx, [rsp+124]
	lea rdx, [rsp+172]
	lea r8,  [rsp+124]
	call vec4_fadd_ADDR
	
	;Result[3] = m[3];
	
	xor rax, rax
	mov rcx, qword [rsp] 
	.lop:
	mov r9, rax
	shl r9, 2
	add r9, 108
	mov edx, [rsp+r9]
	mov dword [rcx+rax*4], edx
	inc rax
	cmp rax, 12
	jnae .lop

.ext:
	add rsp, 256
	mov rsp, rbp
    pop rbp
	pop r12
    ret

;;;;;;;;;;;;;;;;;;;;;;;
; XMM0: FOV Val
; XMM1: aspect ratio
; XMM2: Near val
; XMM3: Far val
; RCX: Mat ADDR
;;;;;;;;;;;;;;;;;;;;;;;
perspective:
	push rbp
	mov rbp, rsp
	sub rsp, 4
	;	T const tanHalfFovy = tan(fovy / static_cast<T>(2));
	mov edx, 0x40000000
	movd xmm4, edx
	divss xmm0,xmm4
	push rcx ;preserve data
	movd r10d, xmm1
	movd r8d, xmm2
	movd r9d, xmm3

	movd ecx, xmm0
	call tan

	movd xmm1,r10d ;restore data
	movd xmm2,r8d
	movd xmm3,r9d
	pop rcx
	mov dword [rsp], eax

	;	Result[0][0](0)  = static_cast<T>(1) / (aspect * tanHalfFovy);
	movd xmm4, dword [rsp]
	mulss xmm4, xmm1
	mov edx, 0x3f800000
	movd xmm5, edx
	divss xmm5, xmm4
	movd dword[rcx], xmm5

	;	Result[1][1](20) = static_cast<T>(1) / (tanHalfFovy);
	movd xmm4, dword [rsp]
	mov edx, 0x3f800000
	movd xmm5, edx
	divss xmm5, xmm4
	movd dword[rcx+20], xmm5

	;	Result[2][2](40) = - (zFar + zNear) / (zFar - zNear);
	movd edx, xmm3
	movd xmm4, edx
	addss xmm4, xmm2

	movd edx, xmm3
	movd xmm5, edx
	subss xmm5, xmm2

	divss xmm4,xmm5

	mov edx, 0xbf800000
	movd xmm5, edx
	mulss xmm4, xmm5
	
	movd dword[rcx+40], xmm4
	;	Result[2][3](56) = - static_cast<T>(1);
	mov dword[rcx+44],0xbf800000
	;	Result[3][2](44) = - (static_cast<T>(2) * zFar * zNear) / (zFar - zNear);
	mov edx, 0x40000000
	movd xmm4, edx
	mulss xmm4, xmm3
	mulss xmm4, xmm2
	
	movd edx, xmm3
	movd xmm5, edx
	subss xmm5, xmm2
	divss xmm4,xmm5
		
	mov edx, 0xbf800000
	movd xmm5, edx
	mulss xmm4, xmm5
	movd dword[rcx+56],xmm4
	;	return Result;
	.pit:
	add rsp, 4
	mov rsp, rbp
    pop rbp
	ret

;;;;;;;;;;;;;;;;;;;;;;;;;
; RCX->r12: eye ADDR
; RDX: center ADDR
; R8: Up ADDR
; R9: Mat ADDR
;;;;;;;;;;;;;;;;;;;;;;;;;
LookAt:
	push r12
	mov r12, rcx
	push rbp
	mov rbp, rsp
	sub rsp, 36

	;vec<3, T, Q> const f(normalize(center - eye));
	xor rax, rax
	.load_center:
		mov r10d, dword [rcx+4*rax]
		mov	dword[rsp+4*rax], r10d
		inc rax
		cmp rax, 3
	jnae .load_center


	movd xmm0, dword [rdx]
	movd xmm1, dword [rsp]
	subss xmm0, xmm1
	movd dword [rsp], xmm0

	movd xmm0, dword [rdx+4]
	movd xmm1, dword [rsp+4]
	subss xmm0, xmm1
	movd dword [rsp+4], xmm0

	movd xmm0, dword [rdx+8]
	movd xmm1, dword [rsp+8]
	subss xmm0, xmm1
	movd dword [rsp+8], xmm0

	mov rcx, rsp
	call vec3_normalize ;Maybe error

	
	;vec<3, T, Q> const s(normalize(cross(f, up)));
	xor rax, rax
	.load_f:
	mov r11, rax
	shl r11, 2
	mov r10d, dword [rsp+r11]
	add r11, 12
	mov	dword[rsp+r11], r10d
	inc rax
	cmp rax, 3
	jnae .load_f

	lea rcx, [rsp+12]
	mov rdx, r8
	mov r8, rcx
	call vec3_cross
	
	lea rcx, [rsp+12]
	call vec3_normalize

	
	;vec<3, T, Q> const u(cross(s, f));
	xor rax, rax
	.load_s:
	mov r11, rax
	shl r11, 2
	add r11, 12
	mov r10d, dword [rsp+r11]
	add r11, 12
	mov	dword[rsp+r11], r10d
	inc rax
	cmp rax, 3
	jnae .load_s

	lea rcx, [rsp+24]
	lea rdx, [rsp]
	mov r8, rcx
	call vec3_cross

    ; lea rcx, [rsp+24]
	; sub rsp, 4
    ; call print_mat
	; add rsp, 4
	; jmp .out

	;mat<4, 4, T, Q> Result(1);
	mov rcx, r9
	call reset_Matrix
	; f -> RSP+0
	; S -> RSP+12
	; u -> RSP+24
	;Result[0][0] = s.x;
	mov ecx, dword [rsp+12]
	mov dword [r9], ecx
	;Result[1][0] = s.y;
	mov ecx, dword [rsp+16]
	mov dword [r9+16], ecx
	;Result[2][0] = s.z;
	mov ecx, dword [rsp+20]
	mov dword [r9+32], ecx
	;Result[0][1] = u.x;
	mov ecx, dword [rsp+24]
	mov dword [r9+4], ecx
	;Result[1][1] = u.y;
	mov ecx, dword [rsp+28]
	mov dword [r9+20], ecx
	;Result[2][1] = u.z;
	mov ecx, dword [rsp+32]
	mov dword [r9+36], ecx

	;Result[0][2] =-f.x;
	movd xmm0, dword [rsp]
	mov ecx, 0xbf800000
	movd xmm1, ecx
	mulss xmm0,xmm1
	movd dword [r9+8], xmm0

	;Result[1][2] =-f.y;
	movd xmm0, dword [rsp+4]
	mov ecx, 0xbf800000
	movd xmm1, ecx
	mulss xmm0,xmm1
	movd dword [r9+24], xmm0

	;Result[2][2] =-f.z;
	movd xmm0, dword [rsp+8]
	mov ecx, 0xbf800000
	movd xmm1, ecx
	mulss xmm0,xmm1
	movd dword [r9+40], xmm0

	;Result[3][0] =-dot(s, eye);
	lea rcx, [rsp+12]
	mov rdx, r12
	call vec3_dot
	movd xmm0, eax
	mov ecx, 0xbf800000
	movd xmm1, ecx
	mulss xmm0,xmm1
	movd dword [r9+48], xmm0
	;Result[3][1] =-dot(u, eye);
	lea rcx, [rsp+24]
	mov rdx, r12
	call vec3_dot
	movd xmm0, eax
	mov ecx, 0xbf800000
	movd xmm1, ecx
	mulss xmm0,xmm1
	movd dword [r9+52], xmm0
	;Result[3][2] = dot(f, eye);
	lea rcx, [rsp]
	mov rdx, r12
	call vec3_dot
	mov dword [r9+56], eax

	;return Result;
	.out:
	add rsp, 36
	mov rsp, rbp
    pop rbp
	pop r12
	ret
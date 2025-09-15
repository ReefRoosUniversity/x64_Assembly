bits 64
segment .text
default rel
struc vec3
    .x resd 1
    .y resd 1
    .z resd 1
endstruc

;Vec3 + Vec3
; x + x
; y + y
; z + z
;Input: rcx, rdx
vec3_fadd:
    push rbp ;unrestore stack
    xor r10, r10
.lop:
    movd xmm0, dword [rcx+4*r10]
    movd xmm1, dword [rdx+4*r10]
    addps xmm0,xmm1
    movd dword [rcx+4*r10], xmm0
    inc r10
    
    cmp r10,2
    jle .lop

	pop	rbp		; restore stack
    ret

;Vec3 - Vec3
;Input: rcx, rdx
vec3_fsub:
    push rbp ;unrestore stack
    xor r10, r10
.lop:
    movd xmm0, dword [rcx+4*r10]
    movd xmm1, dword [rdx+4*r10]
    subps xmm0, xmm1
    movd dword [rcx+4*r10], xmm0
    inc r10
    cmp r10,3
    jnae .lop

	pop	rbp		; restore stack
    ret
;Vec3 * Vec3
;Input: rcx, rdx
vec3_fmul:
    push rbp ;unrestore stack
    xor r10, r10
.lop:
    movd xmm0, dword [rcx+4*r10]
    movd xmm1, dword [rdx+4*r10]
    mulss xmm0, xmm1
    movd dword [rcx+4*r10], xmm0
    inc r10
    
    cmp r10,3
    jle .lop

	pop	rbp		; restore stack
    ret

;;;;;;;;;;;;;;;;;;;;;;;;;;
; RCX: vec addr
; edx: Float scalar
;;;;;;;;;;;;;;;;;;;;;;;;;;
vec3_scalar_fmul:
    push rbp ;unrestore stack

    xor r10, r10
    movd xmm1, edx
.lop:
    movd xmm0, dword [rcx+4*r10]
    mulss xmm0, xmm1
    movd dword [rcx+4*r10], xmm0
    inc r10
    cmp r10,3
    jnae .lop

	pop	rbp		; restore stack
    ret
;;;;;;;;;;;;;;;;;;;;;;;;;;;
; RCX: Vec ADDR
;;;;;;;;;;;;;;;;;;;;;;;;;;
vec3_normalize:
    push rbp
    mov rdx, rcx
    call vec3_dot

    movd xmm0, eax
    rsqrtss xmm0,xmm0
    movd edx, xmm0
    call vec3_scalar_fmul

    pop rbp
    ret
;;;;;;;;;;;;;;;;;;;;;;;;;;;
; RCX: Vec ADDR
; RDX: Vec2 ADDR
; RAX: out dot product
;;;;;;;;;;;;;;;;;;;;;;;;;;
vec3_dot:
    push rbp
    xorps xmm3,xmm3
    xor rax,rax
.lop:
    movd xmm0, dword[rcx+rax*4]
    movd xmm1, dword[rdx+rax*4]
    mulss xmm0, xmm1
    addss xmm3, xmm0
    inc rax
    cmp rax, 3
    jnae .lop

    xor rax, rax
    movd eax, xmm3
    pop rbp 
    ret

;;;;;;;;;;;;;;;;;;;;;;
; RCX: vec1
; RDX: Vex2
; R8: ADDR
;;;;;;;;;;;;;;;;;;;;;;
vec3_cross:
    push rbp
    mov rbp, rsp
    sub rsp, 12
	;x.y * y.z - y.y * x.z,
    movd xmm0, dword [rcx+4]
    movd xmm1, dword [rdx+8]
    mulss xmm0, xmm1
    movd xmm1, dword [rdx+4]
    movd xmm2, dword [rcx+8]
    mulss xmm1, xmm2
    subss xmm0,xmm1
    movd dword [rsp], xmm0

	;x.z * y.x - y.z * x.x,
    movd xmm0, dword [rcx+8]
    movd xmm1, dword [rdx]
    mulss xmm0, xmm1
    movd xmm1, dword [rdx+8]
    movd xmm2, dword [rcx]
    mulss xmm1, xmm2
    subss xmm0,xmm1
    movd dword [rsp+4], xmm0

	;x.x * y.y - y.x * x.y);
    movd xmm0, dword [rcx]
    movd xmm1, dword [rdx+4]
    mulss xmm0, xmm1
    movd xmm1, dword [rdx]
    movd xmm2, dword [rcx+4]
    mulss xmm1, xmm2
    subss xmm0,xmm1
    movd dword [rsp+8], xmm0
    xor rax,rax
    .lop:
        mov edx, dword [rsp+rax*4]
        mov dword [r8+rax*4], edx
    inc rax
    cmp rax,3
    jnae .lop

    add rsp, 12
    mov rsp, rbp
    pop rbp
    ret

;;;;;;;;;;;;;;;;;;;;;;;
; Add floating point matrix 
; RCX: Matrix 1 ADDR
; RDX: Matrix 2 ADDR
;;;;;;;;;;;;;;;;;;;;;;;
mat4x4_fadd:
    push rbp
    xor rax, rax
    .lop:
    movd xmm0, dword [rcx+4*rax]
    movd xmm1, dword [rdx+4*rax]
    addps xmm0,xmm1
    movd dword [rcx+4*rax], xmm0
    inc rax
    cmp rax, 16
    jnae .lop

    pop rbp
    ret
;;;;;;;;;;;;;;;;;;;;;;;
; Sub floating point matrix 
; RCX: Matrix 1 ADDR
; RDX: Matrix 2 ADDR
;;;;;;;;;;;;;;;;;;;;;;;
mat4x4_fsub:
    push rbp
    xor rax, rax
    .lop:
    movd xmm0, dword [rcx+4*rax]
    movd xmm1, dword [rdx+4*rax]
    subps xmm0, xmm1
    movd dword [rcx+4*rax], xmm0
    inc rax
    cmp rax, 16
    jnae .lop

    pop rbp
    ret
;;;;;;;;;;;;;;;;;;;;;;;
; Multiply floating point matrix with Scalar
; RCX: Matrix 1 ADDR
; RDX: Scalar
;;;;;;;;;;;;;;;;;;;;;;;
mat4x4_scalar_fmul:
    push rbp
    mov rbp, rsp   
    xor rax, rax

    .lop:
    movss xmm0, dword [rcx+4*rax]
	movd xmm1, edx
    mulss xmm0,xmm1
    movd dword [rcx+4*rax], xmm0
	
    inc rax
    cmp rax, 16
    jnae .lop

    mov rsp, rbp
    pop rbp
    ret
	
;;;;;;;;;;;;;;;;;;;;;;;
; Multiply Matrix with Matrix
; RCX: Matrix 1 ADDR
; RDX: Matrix 2 ADDR
;;;;;;;;;;;;;;;;;;;;;;;
mat4x4_fmul:
    push rbp
    mov rbp, rsp   
    sub rsp, 64 ;Reserve space in the stack 
    
    ;3 loops; rax, r8 r9
    xor rax, rax
    .lop:
        xor r8,r8
        .lop2:
            xorps xmm3, xmm3 
            xor r9,r9
            .lop3:
                mov r10, rax
                shl r10,2
                add r10, r9
                shl r10, 2 ;convert to bytes because we be using dword
                movss XMM0, dword [rcx+r10] ;Move values into registers
                mov r10, r9
                shl r10,2
                add r10, r8
                shl r10, 2 ;convert to bytes because we be using dword
                movss XMM1, dword [rdx,r10] ; 
                mulss xmm0,xmm1 ;Multiply
                addss XMM3, XMM0 ;Add to total

            inc r9
            cmp r9,4
            jnae .lop3
            mov r10, rax
            shl r10, 2
            add r10, r8
            shl r10, 2

            movd dword [rsp+r10], xmm3;
        inc r8
        cmp r8, 4
        jnae .lop2
    inc rax
    cmp rax, 4
    jnae .lop
	
    xor rax, rax
	.load:
		mov r8d, dword [rsp+4*rax] ;Move value from stack to r8d
		mov dword [rcx+4*rax], r8d ;Move r8d to output 
		inc rax
		cmp rax,16
	jnae .load

    add rsp, 64 ;Restore stack
    mov rsp, rbp
    pop rbp
    ret
;;;;;;;;;;;;;;;;;;;;;;;
; Multiply Matrix with Vec4
; RCX: Matrix ADDR
; RDX: Vec4   ADDR
;;;;;;;;;;;;;;;;;;;;;;;
mat4x4_vec4_fmul:
    push rbp
    mov rbp, rsp

    xor rax, rax
    .lop:
        xor r8,r8
        .lop2:
            mov r9, rax
            shl r9, 2
            add r9, r8

            movd xmm0, dword[rdx+rax*4]
            movd xmm1, dword[rcx+r9*4]
            mulss xmm0,xmm1
            movd dword[rcx+r9*4],xmm0

            inc r8
            cmp r8, 4
            jnae .lop2
        inc rax
        cmp rax, 4
        jnae .lop
    mov rsp, rbp   
    pop rbp
    ret
;;;;;;;;;;;;;;;;;;;;;;;
; Multiply Vect4 with Matrix
; RCX: Vec4   ADDR
; RDX: Matrix ADDR
;;;;;;;;;;;;;;;;;;;;;;;
vec4_mat4x4_fmul:
    push rbp
    mov rbp, rsp
    xor rax, rax
    .lop:
        xor r8,r8
        xorps xmm3,xmm3
        .lop2:
            movd xmm0, dword[rcx+rax*4]
            movd xmm1, dword[rdx+r8*4]
            mulss xmm0,xmm1
            addss xmm3,xmm0

            inc r8
            cmp r8, 4
        jnae .lop2
        movd dword[rcx+4*rax], xmm3
        inc rax
        cmp rax, 4
        jnae .lop
    mov rsp, rbp   
    pop rbp
    ret
;;;;;;;;;;;;;;;;;;;;;;;;;;;
; RCX: ADDR
;;;;;;;;;;;;;;;;;;;;;;;;;;;
reset_Matrix:
	push rbp
	mov  rbp, rsp
    xor rax, rax
    .lop:
    mov qword [rcx+rax*8], 0x0000000
    inc rax
    cmp rax, 8
    jnae .lop
    mov dword [rcx], 0x3f800000
    mov dword [rcx+20], 0x3f800000
    mov dword [rcx+40], 0x3f800000
    mov dword [rcx+60], 0x3f800000

	mov  rsp, rbp
    pop  rbp
    ret
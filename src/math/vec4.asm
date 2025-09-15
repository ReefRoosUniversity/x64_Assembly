;;;;;;;;;;;;;;;;;;;
; RCX: Vec4 ADDR
; EDX: Scalar
; R8: Out ADDR
;;;;;;;;;;;;;;;;;;;
vec4_scalar_fmul_ADDR:
    push rbp
    mov rbp, rsp
    
    xor rax,rax
    movd xmm1, edx
    .lop:
    movd xmm0, [rcx+4*rax]
    mulss xmm0, xmm1
    movd [r8+4*rax], xmm0
    inc rax
    cmp rax, 4
    jnae .lop

    mov rsp, rbp
    pop rbp
    ret

;;;;;;;;;;;;;;;;;;;;;
; RCX: Vec4 1
; RDX: vec4 2
; R8: out ADDR
;;;;;;;;;;;;;;;;;;;;;
vec4_fadd_ADDR:
    movups xmm0, [rcx]  ;Load 4 floating point numbers into a packed register 
    movups xmm1, [rdx]  ;Load 4 floating point numbers into another packed register 
    addps xmm0,xmm1     ;Add the 2 registers together using the "packed" type to allow for efficiency 
    movups [r8], xmm0   ;Return result 
    ret

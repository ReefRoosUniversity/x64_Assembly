;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Degree -> Radian
; ecx: Degree Val
; eax: Output
;;;;;;;;;;;;;;;;;;;;;;
radian:
    push rbp
    mov rbp, rsp

    movd xmm1, ecx
    mov edx, __?float32?__(0.01745329251) ;pi/180
    movd xmm0, edx 
    mulps xmm0, xmm1
    movd eax, xmm0

    mov rsp, rbp   
    pop rbp
    ret
;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Radian -> Degree
; ecx: Radian Val
; eax: Output
;;;;;;;;;;;;;;;;;;;;;;;;;;;
degree:
    push rbp
    mov rbp, rsp

    movd xmm1, ecx
    mov edx, 0x42652ee1 
    movd xmm0, edx 
    mulps xmm0, xmm1
    movd eax, xmm0

    mov rsp, rbp   
    pop rbp
    ret

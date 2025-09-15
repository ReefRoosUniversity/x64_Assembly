struc Camera
    .yaw        resd 1
    .pitch      resd 1
    .speed      resd 1
    .sensitivity resd 1
    .zoom       resd 1
    ;Vecs
    .pos        resd 3
    .front      resd 3
    .up         resd 3
    .right      resd 3
    .world_up   resd 3
endstruc

;;;;;;;;;;;;;;;;;;
; RCX: camera addr
; RDX: Mat ADDR
;;;;;;;;;;;;;;;;;;
Camera.GetViewMatrix:
	push rbp
	mov  rbp, rsp
    sub rsp, 16
    
    movd xmm0, [rcx+Camera.pos]
    movd xmm1, [rcx+Camera.front]
    addss xmm0,xmm1
    movd [rsp],xmm0

    movd xmm0, [rcx+Camera.pos+4]
    movd xmm1, [rcx+Camera.front+4]
    addss xmm0,xmm1
    movd [rsp+4],xmm0

    movd xmm0, [rcx+Camera.pos+8]
    movd xmm1, [rcx+Camera.front+8]
    addss xmm0,xmm1
    movd [rsp+8],xmm0

    mov r9, rdx
    lea rdx, [rsp]
    lea r8,  [rcx+Camera.up]
    lea rcx, [rcx+Camera.pos]
    call LookAt
    add rsp, 16
	mov  rsp, rbp
    pop  rbp
    ret
;;;;;;;;;;;;;;;;;;;;;;
; RCX: Camera ADDR
; RCX: Direction 
;;;;;;;;;;;;;;;;;;;;;;
Camera.ProcessKeyboard:
	push rbp
	mov  rbp, rsp
    sub rsp, 12

    cmp rdx, 0
    jne .forward
    movq xmm1, [deltatime]
    CVTSD2Ss xmm1,xmm1
    movd xmm0, [rcx+Camera.front]
    mulss xmm0,xmm1
    movd xmm2, [rcx+Camera.pos]
    addss xmm0,xmm2
    movd [rcx+Camera.pos], xmm0

    movd xmm0, [rcx+Camera.front+4]
    mulss xmm0,xmm1
    movd xmm2, [rcx+Camera.pos+4]
    addss xmm0,xmm2
    movd [rcx+Camera.pos+4], xmm0

    movd xmm0, [rcx+Camera.front+8]
    mulss xmm0,xmm1
    movd xmm2, [rcx+Camera.pos+8]
    addss xmm0,xmm2
    movd [rcx+Camera.pos+8], xmm0
    jmp .out
    .forward:

    cmp rdx, 1
    jne .backward
    movq xmm1, [deltatime]
    CVTSD2Ss xmm1,xmm1
    movd xmm0, [rcx+Camera.front]
    mulss xmm0,xmm1
    movd xmm2, [rcx+Camera.pos]
    subss xmm2,xmm0
    movd [rcx+Camera.pos], xmm2

    movd xmm0, [rcx+Camera.front+4]
    mulss xmm0,xmm1
    movd xmm2, [rcx+Camera.pos+4]
    subss xmm2,xmm0
    movd [rcx+Camera.pos+4], xmm2

    movd xmm0, [rcx+Camera.front+8]
    mulss xmm0,xmm1
    movd xmm2, [rcx+Camera.pos+8]
    subss xmm2,xmm0
    movd [rcx+Camera.pos+8], xmm2
    jmp .out
    .backward:

    cmp rdx, 2
    jne .right
    movq xmm1, [deltatime]
    CVTSD2Ss xmm1,xmm1
    movd xmm0, [rcx+Camera.right]
    mulss xmm0,xmm1
    movd xmm2, [rcx+Camera.pos]
    addss xmm0,xmm2
    movd [rcx+Camera.pos], xmm0

    movd xmm0, [rcx+Camera.right+4]
    mulss xmm0,xmm1
    movd xmm2, [rcx+Camera.pos+4]
    addss xmm0,xmm2
    movd [rcx+Camera.pos+4], xmm0

    movd xmm0, [rcx+Camera.right+8]
    mulss xmm0,xmm1
    movd xmm2, [rcx+Camera.pos+8]
    addss xmm0,xmm2
    movd [rcx+Camera.pos+8], xmm0
    jmp .out
    .right:

    cmp rdx, 3
    jne .left
    movq xmm1, [deltatime]
    CVTSD2Ss xmm1,xmm1
    movd xmm0, [rcx+Camera.right]
    mulss xmm0,xmm1
    movd xmm2, [rcx+Camera.pos]
    subss xmm2,xmm0
    movd [rcx+Camera.pos], xmm2

    movd xmm0, [rcx+Camera.right+4]
    mulss xmm0,xmm1
    movd xmm2, [rcx+Camera.pos+4]
    subss xmm2,xmm0
    movd [rcx+Camera.pos+4], xmm2

    movd xmm0, [rcx+Camera.right+8]
    mulss xmm0,xmm1
    movd xmm2, [rcx+Camera.pos+8]
    subss xmm2,xmm0
    movd [rcx+Camera.pos+8], xmm2
    jmp .out
    .left:


.out:
    add rsp, 12
	mov  rsp, rbp
    pop  rbp
    ret

;;;;;;;;;;;;;;;;;;;;;;;;;
; RCX: Camera ADDR
; xmm0: xOffset
; xmm1: yOffset
;;;;;;;;;;;;;;;;;;;;;;;;;
Camera.ProcessMouseMovement:
	push rbp
	mov  rbp, rsp

    CVTSD2SS xmm0,xmm0
    CVTSD2SS xmm1,xmm1

    movd xmm2, [rcx+Camera.sensitivity]
    mulss xmm0, xmm2
    mulss xmm1, xmm2

    movd xmm2, [rcx+Camera.yaw]
    addss xmm0, xmm2
    movd [rcx+Camera.yaw], xmm0

    movd xmm2, [rcx+Camera.pitch]
    addss xmm1, xmm2


    movaps xmm0, xmm1
    mov edx, __?float32?__(-89.999)
    movd xmm1, edx
    mov edx, __?float32?__(90.0)
    movd xmm2, edx
    maxss xmm0, xmm1
    minss xmm0, xmm2

    movd [rcx+Camera.pitch], xmm0

    call Camera.updateCameraVectors

	mov  rsp, rbp
    pop  rbp
    ret

Camera.updateCameraVectors:
	push rbp
	mov  rbp, rsp
    sub rsp, 8

    mov qword[rsp],rcx
    ;    front.x = glm::cos(glm::radians(Yaw)) * glm::cos(glm::radians(Pitch));
    mov ecx, [rcx+Camera.yaw]
    call radian
    mov ecx, eax
    call cos
    mov r9d, eax

    mov rcx, qword[rsp]
    mov ecx, [rcx+Camera.pitch]
    call radian
    mov ecx, eax
    call cos

    movd xmm0, eax
    movd xmm1, r9d
    mulss xmm0,xmm1
    
    mov rcx, qword[rsp]
    movd dword[rcx+Camera.front], xmm0
    ;    front.y = glm::sin(glm::radians(Pitch));
    mov ecx, [rcx+Camera.pitch]
    call radian
    mov ecx, eax
    call sin

    mov rcx, [rsp]
    mov dword[rcx+Camera.front+4],eax

    ;    front.z = glm::sin(glm::radians(Yaw)) * glm::cos(glm::radians(Pitch));
    
    mov ecx, [rcx+Camera.yaw]
    call radian
    mov ecx, eax
    call sin
    mov r9d, eax

    mov rcx, qword[rsp]
    mov ecx, [rcx+Camera.pitch]
    call radian
    mov ecx, eax
    call cos

    movd xmm0, eax
    movd xmm1, r9d
    mulss xmm0,xmm1
    
    mov rcx, qword[rsp]
    movd dword[rcx+Camera.front+8], xmm0
    ;    Front = glm::normalize(front);
    lea rcx, [rcx+Camera.front]
    call vec3_normalize
    ;    // also re-calculate the Right and Up vector
    ;    Right = glm::normalize(glm::cross(Front, WorldUp));  // normalize the vectors, because their length gets closer to 0 the more you look up or down which results in slower movement.
    mov r9, [rsp]

    lea rcx, [r9+Camera.front]
    lea rdx, [r9+Camera.world_up]
    lea r8,  [r9+Camera.right]
    call vec3_cross
    lea rcx,  [r9+Camera.right]
    call vec3_normalize
    
    ;    Up = glm::normalize(glm::cross(Right, Front));
    mov r9, [rsp]
    lea rcx, [r9+Camera.right]
    lea rdx, [r9+Camera.front]
    lea r8,  [r9+Camera.up]
    call vec3_cross
    lea rcx,  [r9+Camera.up]
    call vec3_normalize

    add rsp,8
	mov  rsp, rbp
    pop  rbp
    ret
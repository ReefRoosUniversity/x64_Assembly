bits 64
default rel

%include "src\Load_Functions.inc"
%include "src\camera.asm"
%include "src\math\mat4x4.asm"
%include "src\math\matrix_manipulation.asm"
%include "src\math\vec3.asm"
%include "src\math\vec4.asm"
%include "src\math\radians.asm"
%include "src\math\trig.asm"

segment .rodata:
    Vert_SRC: db "#version 330 core",0xa,
              db "layout (location = 0) in vec3 aPos;",0xa,
              db "out vec3 aPos1;",0xa
              db "uniform mat4 projection;",0xa
              db "uniform mat4 model;",0xa
              db "uniform mat4 view;",0xa
              db "void main() {",0xa,
              db    "aPos1 = aPos.xyz+0.5f;",0xa
              db    "gl_Position = projection*view*model*vec4(aPos.xyz, 1.0);",0xa,
              db "}",0xa,0
    Frag_SRC: db "#version 330 core",0xa,
              db "in vec3 aPos1;",0xa
              db "out vec4 FragColor;",0xa,
              db "void main() {",0xa,
              db "    FragColor = vec4(aPos1.xyz,1.0);",0xa
              db "}",0xa,0
    ;Strings are usually lifetime so they go here
    model: db "model",0
	proj: db "projection",0
    _view: db "view",0 
    debug: db "String: %s",10,0
    debugN: db "Number: %d",10,0
    debugF: db "Float: %f",10,0
    matF: db "%f, %f, %f, %f",10,0
    Window_Name: db "How did we get here", 0
segment .data
    Frag_PTR: dq Frag_SRC
    Vert_PTR: dq Vert_SRC
    colour: dd 0.8, 0.8, 0.85, 1.0
    vertices: 
        dd -0.5, -0.5, -0.5, ;0
        dd  0.5, -0.5, -0.5, ;1
        dd  0.5,  0.5, -0.5, ;2
        dd -0.5,  0.5, -0.5, ;3
        dd -0.5, -0.5,  0.5, ;4
        dd  0.5, -0.5,  0.5, ;5 
        dd  0.5,  0.5,  0.5, ;6
        dd -0.5,  0.5,  0.5, ;7
    vertices_Len: equ $-vertices
    indicies: dd 0,1,2, 2,3,0, 4,5,6, 6,7,4, 7,3,0, 0,4,7, 6,2,1, 1,5,6, 0,1,5, 5,4,0, 3,2,6, 6,7,3
    indicies_size: equ $-indicies
    vert_count: equ vertices_Len/4/3
    ;      c0  c1  c2  c3 
    ; -------------------  
    ; r0:  Xx  Yx  Zx  Tx  
    ; r1:  Xy  Yy  Zy  Ty 
    ; r2:  Xz  Yz  Zz  Tz  
    ; r3:   0   0   0   1 
    ;MEMORY:
    ;  Xx,  Xy,  Xz,  0,  
    ;  Yx,  Yy,  Yz,  0,  
    ;  Zx,  Zy,  Zz,  0,
    ;  Tx,  Ty,  Tz,  1
    ;
    ;  0,    4,   8,   12
    ;  16,  20,  24,   28
    ;  32,  36,  40,   44
    ;  48,  52,  56,   60
    rotation_vector: dd  1.0,0.0,0.0
    vec_offset: dd 0.0,0.0,0.0
    
    eye: dd 1.0,0.0,1.0
    center: dd 0.0,0.0,-1.0;-1+3
    up: dd 0.0,1.0,0.0
    angle: dd 0.01
    cam: istruc Camera
        at .yaw, dd 180.0
        at .sensitivity, dd 0.1
        at .pos, dd 1.1, 0.0, 0.0
        at .front, dd 0.0,0.0,-1.0
        ; at .up, dd 0.0,1.0,0.0
        at .world_up, dd 0.0,1.0,0.0
        iend
    last: dq 240.0,240.0 ;1/2 width & height
segment .bss align = 16
    VBO: resd 1
    VAO: resd 1
    EBO: resd 1
    SHDR_ERROR: resd 1
    window_ptr: resq 1
    frag: resq 1
    vert: resd 1
    ShaderProgram: resd 1
    info_log: resb 512
    Mat: resd 16
    projection: resd 16
    view: resd 16
    deltatime: resq 1
    lastFrame: resq 1
segment .text

extern ExitProcess, Sleep,  printf, glfwInit, glClearColor, glClear, glfwWindowHint, glfwCreateWindow, glfwTerminate, glfwMakeContextCurrent, glfwPollEvents, glfwSwapBuffers, glfwWindowShouldClose, glfwSetWindowShouldClose, glfwRequestWindowAttention, wglGetProcAddress, glViewport, glfwGetKey, glfwSetFramebufferSizeCallback, glfwSetCursorPosCallback, glEnable, glfwSetInputMode, glfwGetTime

;Entry Point
global _start	

_start:
    push rbp
	mov  rbp, rsp

    call glfwInit
    mov  rcx, 0x00022002 ;GLFW_CONTEXT_VERSION_MAJOR
    mov  rdx, 3
    call glfwWindowHint

    mov rcx, 0x00022003 ;GLFW_CONTEXT_VERSION_MINOR
    mov rdx, 3
    call glfwWindowHint
    
    mov rcx, 0x00022008 ;GLFW_OPENGL_PROFILE
    mov rdx, 0x00032001 ;GLFW_OPENGL_CORE_PROFILE
    call glfwWindowHint

    mov rcx, 1000;864
    mov rdx, 1000
    mov r8, Window_Name
    mov r9, 0
    mov r10, 0
    call glfwCreateWindow

    mov qword [window_ptr],  rax
    
    mov rcx, rax
    call glfwMakeContextCurrent

    mov rcx, [window_ptr]
    call glfwRequestWindowAttention

    mov rcx, [window_ptr]
    mov rdx, framebuffer_size_callback
    call glfwSetFramebufferSizeCallback

    mov rcx, [window_ptr]
    mov rdx, mouse_callback
    call glfwSetCursorPosCallback

    mov rcx, [window_ptr]
    mov rdx, 0x00033001
    mov r8, 0x00034003
    call glfwSetInputMode

    ;Enable gl_depth_test
    mov rcx, 0x0B71
    call glEnable
    call Load_Funcs ;End of load functions

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Shaders                              
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
VERTEX:
    mov rcx, 0x8B31 ;GL_VERTEX_SHADER
    call [glCreateShader]
    mov [vert], eax

    mov rcx, [vert]
    mov rdx, 1 ;Len of VERT_PTR
    mov r8, Vert_PTR
    mov r9, 0x0
    call [glShaderSource]

    mov rcx, [vert]
    call [glCompileShader]
    
    mov rcx, [vert]
    mov rdx, 0x8B81 ;GL_COMPILE_STATUS
    mov r8, SHDR_ERROR
    call [glGetShaderiv]
    cmp dword [SHDR_ERROR], 1
    je .success
        mov rcx, [vert]
        mov rdx, 511
        mov r8, 0
        mov r9, info_log
        call [glGetShaderInfoLog]
        mov rcx, debug
        mov rdx, info_log
        call printf
    .success:
FRAGMENT:
    mov rcx, 0x8B30 ;GL_FRAGMENT_SHADER
    call [glCreateShader]
    mov [frag], eax

    mov rcx, [frag]
    mov rdx, 1 ;Len of FRAG_PTR
    mov r8, Frag_PTR
    mov r9, 0x0
    call [glShaderSource]

    mov rcx, [frag]
    call [glCompileShader]
    
    mov rcx, [frag]
    mov rdx, 0x8B81 ;GL_COMPILE_STATUS
    mov r8, SHDR_ERROR
    call [glGetShaderiv]
    cmp dword [SHDR_ERROR], 1
    je .success
        mov rcx, [frag]
        mov rdx, 511
        mov r8, 0
        mov r9, info_log
        call [glGetShaderInfoLog]
        mov rcx, debug
        mov rdx, info_log
        call printf
    .success:
SHADER_PROGRAM:
    call [glCreateProgram]
    mov [ShaderProgram],eax

    mov rcx, [ShaderProgram]
    mov rdx, [vert]
    call [glAttachShader]

    mov rcx, [ShaderProgram]
    mov rdx, [frag]
    call [glAttachShader]

    mov rcx, [ShaderProgram]
    call [glLinkProgram]

    mov rcx, [ShaderProgram]
    mov rdx, 0x8B82
    mov r8, SHDR_ERROR
    cmp dword [SHDR_ERROR], 1
    je .success
        mov rcx, [ShaderProgram]
        mov rdx, 511
        mov r8, 0
        mov r9, info_log
        call [glGetShaderInfoLog]
        mov rcx, debug
        mov rdx, info_log
        call printf
    .success:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; VAO, VBO, & EBO
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    mov rcx, 1
    mov rdx, VBO
    call [glGenBuffers]

    mov rcx, 0x8892;GL_ARRAY_BUFFER
    mov rdx, [VBO]
    call [glBindBuffer]

    mov rcx, 0x8892 ;GL_ARRAY_BUFFER
    mov rdx, vertices_Len
    mov r8, vertices
    mov r9, 0x88E4 ;GL_STATIC_DRAW
    call [glBufferData]
   
    mov rcx, 1
    mov rdx, VAO
    call [glGenVertexArrays] ;LOAD LOAD LOAD

    mov rcx, [VAO]
    call [glBindVertexArray]

    mov rcx, 0
    mov rdx, 3
    mov r8 , 0x1406 ; GL_FLOAT
    mov r9, 0;GL_FALSE
    mov r10, 12
    mov r11, 0
    push r10 ;3 * sizeof(float)
    push r11
    call [glVertexAttribPointer]

    mov rcx, 1
    mov rdx, EBO
    call [glGenBuffers]
    
    mov rcx, 0x8893; GL_ELEMENT_ARRAY_BUFFER
    mov rdx, [EBO]
    call [glBindBuffer]

    mov rcx, 0x8893
    mov rdx, indicies_size
    mov r8, indicies
    mov r9, 0x88E4
    call [glBufferData]

    mov rcx, 0
    call [glEnableVertexAttribArray]

    mov rcx, 0x8892
    mov rdx, 0
    call [glBindBuffer]

    movd XMM0, dword [colour+4*0];load colours from memory 
    movd XMM1, dword [colour+4*1]
    movd XMM2, dword [colour+4*2]
    movd XMM3, dword [colour+4*3]
    call glClearColor

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;      RENDER LOOP           
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    mov rcx, cam
    call Camera.updateCameraVectors
    sub rsp, 16
render:
    call KEY_CALLBACK
    
    call glfwGetTime
    movq qword [rsp], xmm0
    movq xmm1, [lastFrame]
    subsd xmm0,xmm1
    movq [deltatime], xmm0
    mov rax, [rsp]
    mov [lastFrame], rax

    mov rcx, 0x00004100;GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT
    call glClear
    
    mov ecx, 0x3fc90ff9
    movd xmm0, ecx
    mov ecx, 0x3f800000
    movd xmm1, ecx
    mov edx, __?float32?__(0.1)
    movd xmm2, edx
    mov r8d, 0x42c80000
    movd xmm3, r8d
    mov rcx, projection
    call perspective

    mov rcx, [ShaderProgram]
    mov rdx, proj
    call [glGetUniformLocation]

    mov rcx, rax
    mov rdx, 1
    mov r8, 0
    mov r9, projection
    call [glUniformMatrix4fv]

    mov rcx, cam
    mov rdx, view
    call Camera.GetViewMatrix

    mov rcx, [ShaderProgram]
    mov rdx, _view
    call [glGetUniformLocation]

    mov rcx, rax
    mov rdx, 1
    mov r8, 0
    mov r9, view
    call [glUniformMatrix4fv]

    mov rcx, Mat
    call reset_Matrix

    ; lea rcx, Mat
    ; mov edx, [angle]
    ; mov r8, rotation_vector
    ; call mat4_rotation

    mov rcx, Mat
    mov rdx, vec_offset
    call mat4_translate

    mov rcx, [ShaderProgram]
    call [glUseProgram]

    mov rcx, [ShaderProgram]
    mov rdx, model
    call [glGetUniformLocation]

    mov rcx, rax
    mov rdx, 1
    mov r8, 0
    mov r9, Mat
    call [glUniformMatrix4fv]

    mov rcx, [VAO]
    call [glBindVertexArray]
    mov rcx, 0x0004
    mov rdx, indicies_size
    mov r8, 0x1405;Vertex Count
    mov r9, 0
    call [glDrawElements]

    ; mov rcx, cam
    ; movd xmm1, [angle]
    ; CVTSS2SD xmm1,xmm1
    ; mov rdx, 0
    ; movq xmm0, rdx 
    ; call Camera.ProcessMouseMovement

    mov rcx, 3 ;~64fps
    call Sleep
    
    mov ecx, dword [angle]
    movd xmm0, ecx
    mov edx, 0x3c23d70a
    movd xmm1, edx
    addss xmm0,xmm1
    movd dword [angle], xmm0

    mov rcx, [window_ptr]
    call glfwSwapBuffers
    call glfwPollEvents

mov rcx, [window_ptr]
call glfwWindowShouldClose
cmp rax, 1
jne render
add rsp ,16
    ;END OF LOOP
_exit:
    call glfwTerminate
    xor rax, rax
	; mov rsp, rbp
	; pop	rbp		; restore stacks
    call ExitProcess
KEY_CALLBACK:
    push rbp
    mov rbp, rsp
    mov rcx, [window_ptr]
    mov rdx, 256
    call glfwGetKey
    cmp rax, 1
    jne .F11_END
        mov rcx, [window_ptr]
        mov rdx, 1
        call glfwSetWindowShouldClose
    .F11_END:
    
	mov rcx, [window_ptr]
    mov rdx, 265
    call glfwGetKey
    cmp rax, 1
    jne .UP_END
        ;movd xmm0, [angle]
        ;mov ecx, 0x3d4ccccd
        ;movd xmm1, ecx
        ;addss xmm0,xmm1
        ;movd dword [angle], xmm0
        movd xmm0, dword [vec_offset+8]
        mov ecx, 0x3d4ccccd
        movd xmm1, ecx
        addss xmm0,xmm1
        movd dword [vec_offset+8],xmm0
    .UP_END:
	
	mov rcx, [window_ptr]
    mov rdx, 264
    call glfwGetKey
    cmp rax, 1
    jne .DOWN_END
        movd xmm0, dword [vec_offset+8]
        mov ecx, 0x3d4ccccd
        movd xmm1, ecx
        subss xmm0,xmm1
        movd dword [vec_offset+8],xmm0
        ;movd xmm0, [angle]
        ;mov ecx, 0x3d4ccccd
        ;movd xmm1, ecx
        ;subss xmm0,xmm1
        ;movd dword [angle], xmm0
    .DOWN_END:

    mov rcx, [window_ptr]
    mov rdx, 263
    call glfwGetKey
    cmp rax, 1
    jne .RIGHTARR_END
        movd xmm0, dword [vec_offset]
        mov ecx, 0x3d4ccccd
        movd xmm1, ecx
        subss xmm0,xmm1
        movd dword [vec_offset],xmm0
    .RIGHTARR_END:
	
	mov rcx, [window_ptr]
    mov rdx, 262
    call glfwGetKey
    cmp rax, 1
    jne .LEFTARR_END
        movd xmm0, dword [vec_offset]
        mov ecx, 0x3d4ccccd
        movd xmm1, ecx
        addss xmm0,xmm1
        movd dword [vec_offset],xmm0
    .LEFTARR_END:

	mov rcx, [window_ptr]
    mov rdx, 87
    call glfwGetKey
    cmp rax, 1
    jne .FORWARD_END
        mov rdx, 0
        mov rcx, cam
        call Camera.ProcessKeyboard
    .FORWARD_END:

	mov rcx, [window_ptr]
    mov rdx, 83
    call glfwGetKey
    cmp rax, 1
    jne .BACKWARD_END
        mov rdx, 1
        mov rcx, cam
        call Camera.ProcessKeyboard
    .BACKWARD_END:
	mov rcx, [window_ptr]
    mov rdx, 68
    call glfwGetKey
    cmp rax, 1
    jne .RIGHT_END
        mov rdx, 2
        mov rcx, cam
        call Camera.ProcessKeyboard
    .RIGHT_END:
	mov rcx, [window_ptr]
    mov rdx, 65
    call glfwGetKey
    cmp rax, 1
    jne .LEFT_END
        mov rdx, 3
        mov rcx, cam
        call Camera.ProcessKeyboard
    .LEFT_END:

    mov rsp, rbp
    pop rbp
    ret

framebuffer_size_callback:
    push rbp
    push rdi
    sub rsp, 24 ;Align Stack?
    lea rbp, [rsp+20]

    ; mov r9, rdx
    ; mov r8, rcx
    ; mov rcx, 0
    ; mov rdx, 0    
    ; call glViewport

    lea rsp, [rbp+4]
    pop rdi,
    pop rbp
    ret
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; RCX: WINDOW PTR
; XMM1: xPos
; XMM2: yPos
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
mouse_callback:
    push rbp
    push rdi
    sub rsp, 56 ;Align Stack?
    lea rbp, [rsp+20]

    movsd qword[rsp], xmm1
    movsd qword[rsp+8], xmm2

    movq xmm0, [rsp]
    movq xmm1, [last]
    subsd xmm0, xmm1
    
    movq xmm1, [last+8]
    movq xmm2, [rsp+8]
    subsd xmm1, xmm2

    mov rcx, cam;Camera addr
    call Camera.ProcessMouseMovement

    mov rcx, qword [rsp]
    mov qword [last], rcx

    mov rcx, qword [rsp+8]
    mov qword [last+8], rcx

    lea rsp, [rbp+36]
    pop rdi,
    pop rbp
    ret
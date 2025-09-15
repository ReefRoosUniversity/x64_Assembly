segment .rodata:
    func.VBO_GEN_FUNC:      db "glGenBuffers",0
    func.VAO_GEN_FUNC:      db "glGenVertexArrays",0
    func.VBO_BIND_FUNC:     db "glBindBuffer",0
    func.BUFFER_DATA_FUNC:  db "glBufferData",0
    func.VERT_ATTR_PTR:     db "glVertexAttribPointer",0
    func.VAO_BIND_FUNC:     db "glBindVertexArray",0
    func.ENABLE_VAO:        db "glEnableVertexAttribArray",0
    func.CREATE_SHADER:     db "glCreateShader",0
    func.SHADER_SOURCE:     db "glShaderSource",0
    func.COMPILE_SHADER     db "glCompileShader",0
    func.GET_SHADER_IV:     db "glGetShaderiv",0
    func.SHADER_INFO_LOG:   db "glGetShaderInfoLog",0
    func.CREATE_PROGRAM:    db "glCreateProgram",0
    func.DELETE_SHADER:     db "glDeleteShader",0
    func.DELETE_VAO:        db "glDeleteVertexArrays",0
    func.DELETE_VBO:        db "glDeleteBuffers",0
    func.DELETE_PROGRAM:    db "glDeleteProgram",0
    func.ATTACH_SHADER:     db "glAttachShader",0
    func.LINK_PROGRAM:      db "glLinkProgram",0
    func.PROGRAM_IV:        db "glGetProgramiv",0
    func.USE_PROGRAM:       db "glUseProgram",0
    func.DRAW_ARRAYS:       db "glDrawArrays",0
    func.DRAW_ELEMENTS:     db "glDrawElements",0
    func.BUFFER_PARAM:      db "glGetBufferParameteriv",0
    func.UNIFORM_LOCATION:  db "glGetUniformLocation",0
    func.UNIFORM_MATRIX:    db "glUniformMatrix4fv",0
segment .bss
    glGenVertexArrays: resq 1
    glGenBuffers: resq 1
    glBindBuffer: resq 1
    glBufferData: resq 1
    glVertexAttribPointer: resq 1
    glBindVertexArray: resq 1
    glEnableVertexAttribArray: resq 1
    glCreateShader: resq 1
    glShaderSource: resq 1
    glCompileShader: resq 1
    glGetShaderiv: resq 1
    glGetShaderInfoLog: resq 1 
    glCreateProgram: resq 1
    glDeleteShader: resq 1
    glDeleteProgram: resq 1
    glDeleteVertexArrays: resq 1
    glDeleteBuffers: resq 1
    glAttachShader: resq 1
    glLinkProgram: resq 1
    glGetProgramiv: resq 1
    glUseProgram: resq 1
    glDrawArrays: resq 1
    glGetBufferParameteriv: resq 1
    glDrawElements: resq 1
    glUniformMatrix4fv: resq 1
    glGetUniformLocation: resq 1
segment .text
; In this I have to request the addresses of functions from windows in order to use them
; I hate windows
Load_Funcs:
    push rbp
	mov  rbp, rsp
    ;Load functions
    mov rcx, func.VBO_GEN_FUNC
    call wglGetProcAddress
    cmp rax, 0;check for error
    je _exit
    mov qword[glGenBuffers], rax 

    mov rcx, func.VBO_BIND_FUNC
    call wglGetProcAddress
    cmp rax, 0;check for error
    je _exit
    mov qword[glBindBuffer], rax 

    mov rcx, func.VERT_ATTR_PTR
    call wglGetProcAddress
    cmp rax, 0;check for error
    je _exit
    mov qword[glVertexAttribPointer], rax 

    mov rcx, func.BUFFER_DATA_FUNC
    call wglGetProcAddress
    cmp rax, 0;check for error
    je _exit
    mov qword[glBufferData], rax 

    mov rcx, func.VAO_BIND_FUNC 
    call wglGetProcAddress
    cmp rax, 0;check for error
    je _exit
    mov qword[glBindVertexArray], rax 
    
    mov rcx, func.ENABLE_VAO
    call wglGetProcAddress
    cmp rax, 0;check for error
    je _exit
    mov qword[glEnableVertexAttribArray], rax 

    mov rcx, func.CREATE_SHADER
    call wglGetProcAddress
    cmp rax, 0;check for error
    je _exit
    mov qword[glCreateShader], rax 
    
    mov rcx, func.SHADER_SOURCE
    call wglGetProcAddress
    cmp rax, 0;check for error
    je _exit
    mov qword[glShaderSource], rax 

    mov rcx, func.COMPILE_SHADER
    call wglGetProcAddress
    cmp rax, 0;check for error
    je _exit
    mov qword[glCompileShader], rax 

    mov rcx, func.GET_SHADER_IV
    call wglGetProcAddress
    cmp rax, 0;check for error
    je _exit
    mov qword[glGetShaderiv], rax 

    mov rcx, func.SHADER_INFO_LOG
    call wglGetProcAddress
    cmp rax, 0;check for error
    je _exit
    mov qword[glGetShaderInfoLog], rax 

    mov rcx, func.CREATE_PROGRAM
    call wglGetProcAddress
    cmp rax, 0;check for error
    je _exit
    mov qword[glCreateProgram], rax 

    mov rcx, func.DELETE_SHADER
    call wglGetProcAddress
    cmp rax, 0;check for error
    je _exit
    mov qword[glDeleteShader], rax 

    mov rcx, func.DELETE_VAO
    call wglGetProcAddress
    cmp rax, 0;check for error
    je _exit
    mov qword[glDeleteVertexArrays], rax 

    mov rcx, func.DELETE_VBO
    call wglGetProcAddress
    cmp rax, 0;check for error
    je _exit
    mov qword[glDeleteBuffers], rax 

    mov rcx, func.DELETE_PROGRAM
    call wglGetProcAddress
    cmp rax, 0;check for error
    je _exit
    mov qword[glDeleteProgram], rax 

    mov rcx, func.ATTACH_SHADER
    call wglGetProcAddress
    cmp rax, 0;check for error
    je _exit
    mov qword[glAttachShader], rax 

    mov rcx, func.LINK_PROGRAM
    call wglGetProcAddress
    cmp rax, 0;check for error
    je _exit
    mov qword[glLinkProgram], rax 

    mov rcx, func.PROGRAM_IV
    call wglGetProcAddress
    cmp rax, 0;check for error
    je _exit
    mov qword[glGetProgramiv], rax 

    mov rcx, func.USE_PROGRAM
    call wglGetProcAddress
    cmp rax, 0;check for error
    je _exit
    mov qword[glUseProgram], rax 

    mov rcx, func.DRAW_ARRAYS
    call wglGetProcAddress
    cmp rax, 0;check for error
    je _exit
    mov qword[glDrawArrays], rax 

    mov rcx, func.BUFFER_PARAM
    call wglGetProcAddress
    cmp rax, 0;check for error
    je _exit
    mov qword[glGetBufferParameteriv], rax 
    
    mov rcx, func.VAO_GEN_FUNC
    call wglGetProcAddress
    cmp rax, 0;check for error
    je _exit
    mov qword[glGenVertexArrays], rax 

    mov rcx, func.DRAW_ELEMENTS
    call wglGetProcAddress
    cmp rax, 0;check for error
    je _exit
    mov qword[glDrawElements], rax 

    mov rcx, func.UNIFORM_LOCATION
    call wglGetProcAddress
    cmp rax, 0;check for error
    je _exit
    mov qword[glGetUniformLocation], rax 

    mov rcx, func.UNIFORM_MATRIX
    call wglGetProcAddress
    cmp rax, 0;check for error
    je _exit
    mov qword[glUniformMatrix4fv], rax 

    mov rsp, rbp
    pop rbp
    ret

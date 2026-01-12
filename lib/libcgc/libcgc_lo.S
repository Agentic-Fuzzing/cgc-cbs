.globl _start
_start:
#if defined(__arm__)
    bl cgc_initialize_secret_page
    bl __libc_csu_init
    bl main
    b _exit
#elif defined(__i386__)
    andl $-16, %esp
    call cgc_initialize_secret_page
    call __call_init_array
    call main
    mov %eax, (%esp)
    call _exit
#elif defined(__x86_64__)
    andq $-16, %rsp
    call cgc_initialize_secret_page
    call __call_init_array
    call main
    mov %eax, %edi
    call _exit
#else
#error unknown isa
#endif

/* Call constructors in .init_array */
.section .text
#if defined(__i386__)
__call_init_array:
    pushl %ebx
    pushl %esi
    pushl %edi
    
    movl $__init_array_start, %esi
    movl $__init_array_end, %edi
    
.L_init_loop:
    cmpl %edi, %esi
    jge .L_init_done
    
    movl (%esi), %eax
    call *%eax
    
    addl $4, %esi
    jmp .L_init_loop
    
.L_init_done:
    popl %edi
    popl %esi
    popl %ebx
    ret
#elif defined(__x86_64__)
__call_init_array:
    pushq %rbx
    pushq %r12
    pushq %r13
    
    leaq __init_array_start(%rip), %r12
    leaq __init_array_end(%rip), %r13
    
.L_init_loop:
    cmpq %r13, %r12
    jge .L_init_done
    
    movq (%r12), %rax
    call *%rax
    
    addq $8, %r12
    jmp .L_init_loop
    
.L_init_done:
    popq %r13
    popq %r12
    popq %rbx
    ret
#endif

format pe64 dll efi
entry main

section '.text' code executable readable

main:
    mov         [ImageHandle], rcx
    mov         [SystemTable], rdx

    ; shadow space 32 bytes + pad 8 bytes
    sub         rsp, 40

    mov         rax, [rdx + 64]             ; SystemTable->ConOut
    mov         [ConOut], rax
    mov         rax, [rax + 8]              ; ConOut->OutputString
    mov         [OutputString], rax

    mov         rax, [rdx + 96]             ; SystemTable->BootServices
    mov         [BootServices], rax
    mov         rax, [rax + 96]            ; BootServices->WaitForEvent
    mov         [WaitForEvent], rax

    mov         rdx, [SystemTable]          ; SystemTable
    mov         rax, [rdx + 48]             ; SystemTable->ConIn
    mov         [ConIn], rax
    mov         rax, [rax + 16]             ; ConIn->WaitForKey
    mov         [WaitForKey], rax

    mov         rcx, [ConOut]
    lea         rdx, [_hello]
    call        [OutputString]

    mov         rcx, 1
    lea         rdx, [WaitForKey]
    lea         r8, [Index]
    mov         rax, [WaitForEvent]
    call        rax

    add         rsp, 40
    xor         eax, eax
    ret

section '.data' data readable writeable
    ImageHandle     dq ?
    SystemTable     dq ?
    ConOut          dq ?
    ConIn           dq ?
    OutputString    dq ?
    WaitForEvent    dq ?
    WaitForKey      dq ?
    BootServices    dq ?
    Index           dq ?
    _hello          du 'Hello UEFI! Press any key to exit...', 13, 10, 0

section '.reloc'
    db 0

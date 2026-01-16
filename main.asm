format pe64 dll efi
entry main

section '.text' code executable readable

main:
    push        r12

    mov         rax, [rdx + 64]             ; ConOut
    mov         r8, [rdx + 48]              ; ConInt
    mov         r9, [rdx + 96]              ; BootServices

    mov         r10, [rax + 8]              ; ConOut->OutputString
    mov         r11, [r8 + 16]              ; ConIn->WaitForKey
    mov         r12, [r9 + 96]              ; BootServices->WaitForEvent

    mov         [ConOut], rax
    mov         [ConIn], r8
    mov         [BootServices], r9

    mov         [OutputString], r10
    mov         [WaitForKey], r11
    mov         [WaitForEvent], r12

    mov         [ImageHandle], rcx
    mov         [SystemTable], rdx

    sub         rsp, 96

    mov         rcx, [ConOut]
    lea         rdx, [_hello]
    call        [OutputString]

    lea         rcx, [GOP_GUID]
    xor         edx, edx
    lea         r8, [GOP]
    mov         rax, [BootServices]
    mov         rax, [rax + 320]            ; BootServices->LocateProtocol
    call        rax

    test        eax, eax
    jnz         .end

    mov         rax, [GOP]
    mov         [Color], 0x00FF0000

    mov         rcx, rax                    ; Protocol interface
    lea         rdx, [Color]                ; BltBuffer
    xor         r8d, r8d                    ; BltOpration: EfiBltVideoFill
    xor         r9d, r9d                    ; Source X

    mov         qword [rsp + 32], 0         ; Source Y
    mov         qword [rsp + 40], 400       ; Desktination X
    mov         qword [rsp + 48], 300       ; Destination Y
    mov         qword [rsp + 56], 200       ; Width
    mov         qword [rsp + 64], 200       ; Height
    mov         qword [rsp + 72], 0         ; Delta

    mov         rax, [rax + 16]             ; GOP->Blt
    call        rax

    mov         ecx, 1                      ; Event count
    lea         rdx, [WaitForKey]
    lea         r8, [Index]
    call        [WaitForEvent]

.end:
    add         rsp, 96
    pop         r12
    xor         eax, eax
    ret


section '.data' data readable writeable
    ; https://uefi.org/specs/UEFI/2.10/12_Protocols_Console_Support.html
    GOP_GUID        db 0xde, 0xa9, 0x42, 0x90, 0xdc, 0x23, 0x38, 0x4a,          \
                       0x96, 0xfb, 0x7a, 0xde, 0xd0, 0x80, 0x51, 0x6a

section '.bss' data readable writeable
    ImageHandle     dq ?
    SystemTable     dq ?

    ConOut          dq ?
    OutputString    dq ?
    Index           dq ?

    ConIn           dq ?
    WaitForKey      dq ?

    BootServices    dq ?
    WaitForEvent    dq ?

    GOP             dq ?

    Color           dd ?

    _hello          du "Hello World", 0xa

section '.reloc'
    db 0

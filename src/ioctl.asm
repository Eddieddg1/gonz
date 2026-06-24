global termios_off
global termios_on
global winsize
global win

SECTION .bss
  orig_termios resb 60
  new_termios resb 60
  win resb 8

SECTION .text
termios_off:
  mov rax, 16
  mov rdi, 0
  mov rsi, 0x5401
  lea rdx, [rel orig_termios]
  syscall

  lea rsi, [rel orig_termios]
  lea rdi, [rel new_termios]
  mov rcx, 60
  rep movsb

  mov ax, [rel new_termios+12]
  and ax, 0x7FF4
  mov [rel new_termios+12], ax

  mov rax, 16
  mov rdi, 0
  mov rsi, 0x5402
  lea rdx, [rel new_termios]
  syscall

  ret

termios_on:
  mov rax, 16
  mov rdi, 0
  mov rsi, 0x5402
  lea rdx, [rel orig_termios]
  syscall

  ret

winsize:
  mov rax, 16
  mov rdi, 0
  mov rsi, 0x5413
  lea rdx, [rel win]
  syscall

  ret

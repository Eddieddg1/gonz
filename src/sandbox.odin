package sandbox

import "core:fmt"
import "core:os"

foreign {
    termios_off :: proc "c" () ---
    termios_on :: proc "c" () ---
    winsize :: proc "c" () ---
    win: [8]u8
}

key_enter:  byte : 10
key_esc:    byte : 27
key_colon:  byte : 58
key_i:      byte : 105
key_q:      byte : 113
key_v:      byte : 118
key_w:      byte : 119

should_exit : int = 0
should_save : int = 0

main :: proc() {
  input: [1]byte

  termios_off()
  fmt.print("\x1b[?1049h")
  fmt.printf("\x1b[H")
  fmt.printf("\x1b7")

  winsize()
  win_row := u16(win[0]) | (u16(win[1]) << 8)
  win_col := u16(win[2]) | (u16(win[3]) << 8)

  fmt.printfln("row: %i", win_row)
  fmt.printfln("column: %i", win_col)

  for {
    mode_disp(win_row, "Normal")
    fmt.printf("\x1b8")
    
    os.read(os.stdin, input[:])

    switch {
    case input[0] == key_colon:
      command_mode(win_row)
    case input[0] == key_i:
      input_mode(win_row)
    case input[0] == key_v:
      visual_mode(win_row)
    }

    if should_exit == 1 {
      break
    }
    if should_save == 1 {
    }
  }

  fmt.print("\x1b[?1049l")
  termios_on()
}

mode_disp :: proc(mode_line: u16, mode: string) {
  fmt.printf("\x1b8")
  fmt.printf("\x1b[%i;1H", mode_line)
  fmt.printf("\x1b[2K")
  fmt.printf("\x1b[%i;1H", mode_line)
  fmt.printf("%s Mode", mode)
}

input_mode :: proc(row: u16) {
  mode_disp(row, "Input")

  input: [1]byte
  for { 
    os.read(os.stdin, input[:])
    if input[0] == key_esc do break
    fmt.printf("%c", input[0]) 
    fmt.printf("\x1b7")
  }
}

command_mode :: proc(row: u16) -> int {
  mode_disp(row, "Command")

  command_row := row -1
  fmt.printf("\x1b[%i;1H", command_row)
  fmt.printf(":")

  n := 0
  input: [32]byte

  for i := 0; i < len(input); i += 1 {
    input[n] = 0 
  }

  for n < len(input) && (input[0] == 0 || input[n-1] != key_enter) { 
    os.read(os.stdin, input[n:n + 1])
    if input[n] == key_esc do break

    fmt.printf("%c", input[n]) 
    n += 1
  }

  switch {
  case input[0] == key_q && input[1] == key_enter:
    should_exit = 1
  case input[0] == key_w && input[1] == key_enter:
    should_save = 1
  case input[0] == key_w && input[1] == key_q && input[2] == key_enter:
    should_save = 1
    should_exit = 1
  }
  
  fmt.printf("i\x1b[2K")
  return 0
}

visual_mode :: proc(row: u16) {
  mode_disp(row, "Visual")

  input: [1]byte
  for { 
    os.read(os.stdin, input[:])
    if input[0] == key_esc do break
    fmt.printf("\x1b7")
  }
}

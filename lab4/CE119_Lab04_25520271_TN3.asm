#================================================================
# CE119 - LAB 04 - TN3: Phep chia va doi so sang chuoi thap phan
# MSSV: 25520271   d = 1   a = 41, b = 4   N = 25520271
#================================================================
        .data
dtests: .word 100, 7
        .word 0xFFFFFFFF, 10
        .word 7, 10
        .word 25520271, 10              # N : 10
        .word 12345, 0                  # chia cho 0
utests: .word 0, 7, 10, 4294967295, 25520271, 1000000001
mtests: .word 4294967295, 25520271, 9
buf:    .space 16
t0msg:  .asciiz "Buoc 3.1: a : b = 41 : 4 -> "
t1msg:  .asciiz "Buoc 3.2: divu_sw / divu (thuong so_du)\n"
t2msg:  .asciiz "Buoc 3.3: utoa / syscall 36\n"
t3msg:  .asciiz "Cau 3.3: (x * 0xCCCCCCCD)_hi >> 3 / divu (x/10)\n"
slash:  .asciiz " / "

        .text
        .globl main
main:
        # --- vet cua a : b (dat breakpoint o div_step neu can) ---
        la    $a0, t0msg
        li    $v0, 4
        syscall
        li    $a0, 41
        li    $a1, 4
        jal   divu_sw
        move  $a0, $v0
        move  $a1, $v1
        jal   print_pair

        # --- Buoc 3.2 ---
        la    $a0, t1msg
        li    $v0, 4
        syscall
        la    $s0, dtests
        li    $s1, 5
div_test:
        lw    $s2, 0($s0)
        lw    $s3, 4($s0)
        move  $a0, $s2
        move  $a1, $s3
        jal   divu_sw
        move  $a0, $v0
        move  $a1, $v1
        jal   print_pair
        divu  $s2, $s3                  # phan cung (MARS khong bao loi khi chia 0)
        mflo  $a0
        mfhi  $a1
        jal   print_pair
        addiu $s0, $s0, 8
        addiu $s1, $s1, -1
        bne   $s1, $zero, div_test

        # --- Buoc 3.3 ---
        la    $a0, t2msg
        li    $v0, 4
        syscall
        la    $s0, utests
        li    $s1, 6
utoa_test:
        lw    $s2, 0($s0)
        move  $a0, $s2
        la    $a1, buf
        jal   utoa
        la    $a0, buf                  # chuoi do utoa tao
        li    $v0, 4
        syscall
        la    $a0, slash
        li    $v0, 4
        syscall
        move  $a0, $s2                  # doi chieu bang syscall 36
        li    $v0, 36
        syscall
        li    $a0, 10
        li    $v0, 11
        syscall
        addiu $s0, $s0, 4
        addiu $s1, $s1, -1
        bne   $s1, $zero, utoa_test

        # --- Cau 3.3: chia cho 10 bang phep nhan voi 0xCCCCCCCD ---
        la    $a0, t3msg
        li    $v0, 4
        syscall
        la    $s0, mtests
        li    $s1, 3
        li    $s4, 0xCCCCCCCD
        li    $s5, 10
magic_test:
        lw    $s2, 0($s0)
        multu $s2, $s4
        mfhi  $a0
        srl   $a0, $a0, 3               # thuong theo phep nhan
        divu  $s2, $s5
        mflo  $a1                       # thuong theo divu
        jal   print_pair
        addiu $s0, $s0, 4
        addiu $s1, $s1, -1
        bne   $s1, $zero, magic_test

        li    $v0, 10
        syscall

#----------------------------------------------------------------
# divu_sw: chia khong dau theo giai thuat trong slide (33 buoc)
#   vao : $a0 = so bi chia, $a1 = so chia
#   ra  : $v0 = thuong, $v1 = so du
#           so chia = 0 -> $v0 = 0xFFFFFFFF, $v1 = so bi chia
#   dung: $t0-$t7 ; thu tuc la, khong dung div/divu
#   So du 64 bit = ($t1:$t0), So chia 64 bit = ($t3:$t2), Thuong = $v0
#----------------------------------------------------------------
divu_sw:
        bne   $a1, $zero, div_init
        li    $v0, -1                   
        move  $v1, $a0
        jr    $ra
div_init:
        move  $t0, $a0                  
        move  $t1, $zero                
        move  $t2, $zero                
        move  $t3, $a1                 
        move  $v0, $zero                
        li    $t4, 33                   
div_step:
        # So chia <= So du ?  (so sanh 64 bit khong dau)
        sltu  $t5, $t3, $t1             
        bne   $t5, $zero, div_sub
        bne   $t3, $t1, div_no        
        sltu  $t5, $t0, $t2             
        bne   $t5, $zero, div_no
div_sub:
        sltu  $t6, $t0, $t2            
        subu  $t0, $t0, $t2             
        subu  $t1, $t1, $t3
        subu  $t1, $t1, $t6
        sll   $v0, $v0, 1               
        ori   $v0, $v0, 1
        j     div_shr
div_no:
        sll   $v0, $v0, 1               
div_shr:
        sll   $t7, $t3, 31              
        srl   $t2, $t2, 1
        or    $t2, $t2, $t7
        srl   $t3, $t3, 1
        addiu $t4, $t4, -1
        bne   $t4, $zero, div_step
        move  $v1, $t0                  
        jr    $ra

#----------------------------------------------------------------
# utoa: doi so khong dau sang chuoi thap phan
#   vao : $a0 = gia tri, $a1 = dia chi vung dem (>= 11 byte)
#   ra  : $v0 = so chu so ; chuoi ket thuc bang byte 0
#   dung: $s0-$s2 (cat/khoi phuc), goi divu_sw, rev_range
#----------------------------------------------------------------
utoa:
        addiu $sp, $sp, -16
        sw    $ra, 12($sp)
        sw    $s0, 8($sp)
        sw    $s1, 4($sp)
        sw    $s2, 0($sp)
        move  $s0, $a0                  
        move  $s1, $a1                  
        move  $s2, $zero               
utoa_digit:                             
        move  $a0, $s0
        li    $a1, 10
        jal   divu_sw
        move  $s0, $v0                  
        addiu $v1, $v1, 48              
        addu  $t0, $s1, $s2
        sb    $v1, 0($t0)
        addiu $s2, $s2, 1
        bne   $s0, $zero, utoa_digit
        addu  $t0, $s1, $s2
        sb    $zero, 0($t0)             
        move  $a0, $s1                  
        move  $a1, $zero
        addiu $a2, $s2, -1
        jal   rev_range
        move  $v0, $s2
        lw    $s2, 0($sp)
        lw    $s1, 4($sp)
        lw    $s0, 8($sp)
        lw    $ra, 12($sp)
        addiu $sp, $sp, 16
        jr    $ra

#----------------------------------------------------------------
# utoa_hw: ban sao cua utoa, dung divu/mflo/mfhi thay divu_sw (de do)
#   vao/ra: nhu utoa
#----------------------------------------------------------------
utoa_hw:
        addiu $sp, $sp, -16
        sw    $ra, 12($sp)
        sw    $s0, 8($sp)
        sw    $s1, 4($sp)
        sw    $s2, 0($sp)
        move  $s0, $a0
        move  $s1, $a1
        move  $s2, $zero
        li    $t1, 10
uhw_digit:
        divu  $s0, $t1
        mflo  $s0
        mfhi  $v1
        addiu $v1, $v1, 48
        addu  $t0, $s1, $s2
        sb    $v1, 0($t0)
        addiu $s2, $s2, 1
        bne   $s0, $zero, uhw_digit
        addu  $t0, $s1, $s2
        sb    $zero, 0($t0)
        move  $a0, $s1
        move  $a1, $zero
        addiu $a2, $s2, -1
        jal   rev_range
        move  $v0, $s2
        lw    $s2, 0($sp)
        lw    $s1, 4($sp)
        lw    $s0, 8($sp)
        lw    $ra, 12($sp)
        addiu $sp, $sp, 16
        jr    $ra


rev_range:
        slt   $t0, $a1, $a2
        beq   $t0, $zero, rev_done
        addu  $t1, $a0, $a1             
        addu  $t2, $a0, $a2             
        lbu   $t0, 0($t1)
        lbu   $t3, 0($t2)
        sb    $t3, 0($t1)
        sb    $t0, 0($t2)
        addiu $a1, $a1, 1
        addiu $a2, $a2, -1
        j     rev_range
rev_done:
        jr    $ra

print_pair:
        move  $t9, $a1
        li    $v0, 34               
        syscall
        li    $a0, 32               
        li    $v0, 11
        syscall
        move  $a0, $t9
        li    $v0, 34
        syscall
        li    $a0, 10               
        li    $v0, 11
        syscall
        jr    $ra

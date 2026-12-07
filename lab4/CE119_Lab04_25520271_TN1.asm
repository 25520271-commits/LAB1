#================================================================
# CE119 - LAB 04 - TN1: Phep cong, co nho (C) va co tran (V)
# MSSV: 25520271   d = 1   P(1) = (0xFFFFFFF0, 0x00000020)
# Chuong trinh chinh goi add_flags cho 5 cap cua Bang 5 va in
# (tong, ma co) bang print_pair.
#================================================================
        .data
pairs:  .word 0x7FFFFFFF, 0x00000001
        .word 0xFFFFFFFF, 0x00000001
        .word 0x80000000, 0x80000000
        .word 0x00000001, 0x00000002
        .word 0xFFFFFFF0, 0x00000020      
title:  .asciiz "TN1 - MSSV 25520271 - add_flags: <tong> <C+2V>\n"

        .text
        .globl main
main:
        la    $a0, title
        li    $v0, 4
        syscall

        la    $s0, pairs                
        li    $s1, 5                    
next_pair:
        lw    $a0, 0($s0)               
        lw    $a1, 4($s0)               
        jal   add_flags
        move  $a0, $v0                  
        move  $a1, $v1                  
        jal   print_pair
        addiu $s0, $s0, 8
        addiu $s1, $s1, -1
        bne   $s1, $zero, next_pair

        li    $v0, 10                   
        syscall

#----------------------------------------------------------------
# add_flags: cong A + B, tinh co nho C (khong dau) va tran V (co dau)
#   vao : $a0 = A, $a1 = B
#   ra  : $v0 = 32 bit thap cua A + B ; $v1 = C + 2V
#   dung: $t0, $t1, $t2 ; thu tuc la, khong re nhanh, 9 lenh
#   C = (S <u A)            (co nho ra khi tong "nho hon" toan hang)
#   V = bit31 of ((A ^ S) & (B ^ S))  (A, B cung dau va S khac dau)
#----------------------------------------------------------------
add_flags:
        addu  $v0, $a0, $a1             
        sltu  $t0, $v0, $a0             
        xor   $t1, $a0, $v0             
        xor   $t2, $a1, $v0             
        and   $t1, $t1, $t2             
        srl   $t1, $t1, 31              
        sll   $t1, $t1, 1               
        or    $v1, $t0, $t1             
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

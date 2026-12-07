#================================================================
# CE119 - LAB 04 - TN2: Phep nhan dich-cong 32 x 32 -> 64 bit
# MSSV: 25520271   d = 1   x = 7, y = 12   N = 25520271
# Moi cap in 4 dong (cao thap): multu_sw, multu, mult_sw, mult
#================================================================
        .data
tests:  .word 0xFFFFFFFF, 0xFFFFFFFF
        .word 0x80000000, 0x80000000
        .word 0x7FFFFFFF, 0x80000000
        .word 25520271,   25520271      # N x N
        .word -25520271,  25520271      # (-N) x N
hdr0:   .asciiz "Buoc 2.2: x(d) * y(d) = 7 * 12 ->\n"
hdr:    .asciiz "--- cap A x B ---\n"

        .text
        .globl main
main:

        la    $a0, hdr0
        li    $v0, 4
        syscall
        li    $a0, 7
        li    $a1, 12
        jal   multu_sw
        move  $a0, $v1
        move  $a1, $v0
        jal   print_pair

        la    $s0, tests
        li    $s1, 5
test_loop:
        la    $a0, hdr
        li    $v0, 4
        syscall
        lw    $s2, 0($s0)               
        lw    $s3, 4($s0)               
        move  $a0, $s2                  
        move  $a1, $s3
        jal   multu_sw
        move  $a0, $v1
        move  $a1, $v0
        jal   print_pair

        multu $s2, $s3                  
        mfhi  $a0
        mflo  $a1
        jal   print_pair

        move  $a0, $s2                  
        move  $a1, $s3
        jal   mult_sw
        move  $a0, $v1
        move  $a1, $v0
        jal   print_pair

        mult  $s2, $s3                  
        mfhi  $a0
        mflo  $a1
        jal   print_pair

        addiu $s0, $s0, 8
        addiu $s1, $s1, -1
        bne   $s1, $zero, test_loop

        li    $v0, 10
        syscall

multu_sw:
        move  $t0, $a0                  
        move  $t1, $zero                
        move  $t2, $a1                  
        move  $v0, $zero                
        move  $v1, $zero
        li    $t3, 32                   
mul_loop:
        andi  $t4, $t2, 1               
        beq   $t4, $zero, mul_shift
        addu  $v0, $v0, $t0             
        sltu  $t5, $v0, $t0            
        addu  $v1, $v1, $t1             
        addu  $v1, $v1, $t5             
mul_shift:
        srl   $t5, $t0, 31              
        sll   $t1, $t1, 1               
        or    $t1, $t1, $t5
        sll   $t0, $t0, 1
        srl   $t2, $t2, 1               
        addiu $t3, $t3, -1
        bne   $t3, $zero, mul_loop
        jr    $ra

mult_sw:
        addiu $sp, $sp, -8
        sw    $ra, 4($sp)
        sw    $s0, 0($sp)

        xor   $s0, $a0, $a1
        srl   $s0, $s0, 31              

        sra   $t0, $a0, 31              
        xor   $a0, $a0, $t0
        subu  $a0, $a0, $t0
        sra   $t0, $a1, 31              
        xor   $a1, $a1, $t0
        subu  $a1, $a1, $t0

        jal   multu_sw                  

        beq   $s0, $zero, mult_done
        sltiu $t0, $v0, 1               
        subu  $v0, $zero, $v0
        nor   $v1, $v1, $zero
        addu  $v1, $v1, $t0
mult_done:
        lw    $s0, 0($sp)
        lw    $ra, 4($sp)
        addiu $sp, $sp, 8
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

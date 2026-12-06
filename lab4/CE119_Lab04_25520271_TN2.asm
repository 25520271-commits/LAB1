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
        # Buoc 2.2: dat breakpoint o mul_loop de theo doi 4 vong dau
        la    $a0, hdr0
        li    $v0, 4
        syscall
        li    $a0, 7
        li    $a1, 12
        jal   multu_sw
        move  $a0, $v1
        move  $a1, $v0
        jal   print_pair

        # Buoc 2.3: 5 cap kiem thu
        la    $s0, tests
        li    $s1, 5
test_loop:
        la    $a0, hdr
        li    $v0, 4
        syscall
        lw    $s2, 0($s0)               # A
        lw    $s3, 4($s0)               # B

        move  $a0, $s2                  # 1) multu_sw
        move  $a1, $s3
        jal   multu_sw
        move  $a0, $v1
        move  $a1, $v0
        jal   print_pair

        multu $s2, $s3                  # 2) multu (doi chieu)
        mfhi  $a0
        mflo  $a1
        jal   print_pair

        move  $a0, $s2                  # 3) mult_sw
        move  $a1, $s3
        jal   mult_sw
        move  $a0, $v1
        move  $a1, $v0
        jal   print_pair

        mult  $s2, $s3                  # 4) mult (doi chieu)
        mfhi  $a0
        mflo  $a1
        jal   print_pair

        addiu $s0, $s0, 8
        addiu $s1, $s1, -1
        bne   $s1, $zero, test_loop

        li    $v0, 10
        syscall

#----------------------------------------------------------------
# multu_sw: nhan khong dau 32 x 32 -> 64 bit theo giai thuat dich-cong
#   vao : $a0 = so bi nhan, $a1 = so nhan
#   ra  : $v0 = 32 bit thap, $v1 = 32 bit cao cua tich
#   dung: $t0-$t5 ; thu tuc la ; dung 32 vong
#   So bi nhan 64 bit = ($t1:$t0), So nhan = $t2, Tich = ($v1:$v0)
#----------------------------------------------------------------
multu_sw:
        move  $t0, $a0                  # SBN thap = so bi nhan
        move  $t1, $zero                # SBN cao = 0
        move  $t2, $a1                  # so nhan
        move  $v0, $zero                # Tich = 0
        move  $v1, $zero
        li    $t3, 32                   # bo dem vong
mul_loop:
        andi  $t4, $t2, 1               # bit 0 cua so nhan
        beq   $t4, $zero, mul_shift
        addu  $v0, $v0, $t0             # Tich thap += SBN thap
        sltu  $t5, $v0, $t0             # nho tu nua thap (co C)
        addu  $v1, $v1, $t1             # Tich cao += SBN cao
        addu  $v1, $v1, $t5             #          + nho
mul_shift:
        srl   $t5, $t0, 31              # bit 31 cua SBN thap
        sll   $t1, $t1, 1               # dich trai SBN 64 bit
        or    $t1, $t1, $t5
        sll   $t0, $t0, 1
        srl   $t2, $t2, 1               # dich phai so nhan
        addiu $t3, $t3, -1
        bne   $t3, $zero, mul_loop
        jr    $ra

#----------------------------------------------------------------
# mult_sw: nhan co dau bu 2, 32 x 32 -> 64 bit
#   vao : $a0, $a1 (co dau)
#   ra  : $v0 = 32 bit thap, $v1 = 32 bit cao
#   dung: $t0-$t5, $s0 (cat/khoi phuc), goi multu_sw
#   Lay tri tuyet doi bang subu, dau tich = dau(A) xor dau(B)
#----------------------------------------------------------------
mult_sw:
        addiu $sp, $sp, -8
        sw    $ra, 4($sp)
        sw    $s0, 0($sp)

        xor   $s0, $a0, $a1
        srl   $s0, $s0, 31              # $s0 = 1 neu tich am

        sra   $t0, $a0, 31              # |A| = (A xor m) - m, m = A>>31
        xor   $a0, $a0, $t0
        subu  $a0, $a0, $t0
        sra   $t0, $a1, 31              # |B|
        xor   $a1, $a1, $t0
        subu  $a1, $a1, $t0

        jal   multu_sw                  # |A| * |B|

        beq   $s0, $zero, mult_done
        # doi dau tich 64 bit: -(H:L) = (~H + (L==0)) : (0 - L)
        sltiu $t0, $v0, 1               # $t0 = 1 neu L == 0
        subu  $v0, $zero, $v0
        nor   $v1, $v1, $zero
        addu  $v1, $v1, $t0
mult_done:
        lw    $s0, 0($sp)
        lw    $ra, 4($sp)
        addiu $sp, $sp, 8
        jr    $ra

#----------------------------------------------------------------
# print_pair (cap san): in $a0 va $a1 dang hex, cach nhau dau cach, roi xuong dong
#   vao: $a0, $a1 ; dung: $t9, $v0 ; khong goi thu tuc khac
#----------------------------------------------------------------
print_pair:
        move  $t9, $a1
        li    $v0, 34               # in so nguyen dang hex
        syscall
        li    $a0, 32               # dau cach
        li    $v0, 11
        syscall
        move  $a0, $t9
        li    $v0, 34
        syscall
        li    $a0, 10               # xuong dong
        li    $v0, 11
        syscall
        jr    $ra

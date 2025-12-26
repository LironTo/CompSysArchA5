.data


array_of_cust: .space 40
str_name: .space 100
main_menu: .asciiz "\nMain Menu:\n1. add_customer\n2. display_customer\n3. update_balance\n4. delete_customer\n5. exit_program\nEnter your choice (1-5): "
invalid_cho: .asciiz "Invalid choice. Please enter a number between 1 and 5.\n"
ent_id: .asciiz "Enter ID: "
ent_name: .asciiz "Enter Name: "
ent_bal: .asciiz "Enter Balance: "
err_exists_i: .asciiz "Error: Customer "
err_exists_ii: .asciiz " already exists\n"
err_not_exists: .asciiz " doesn’t exist\n"
added_i: .asciiz "Success: Customer "
added_ii: .asciiz " was added\n"
succ: .asciiz "Success: "
comma: .asciiz ", "
enter: .asciiz "\n"
ent_new_bal: .asciiz "Enter New Balance: "
deleted: .asciiz " deleted\n"
succ_cust: .asciiz "Success: Customer "


.text

main: # Main menu for the DBMS
	li $v0, 4
	la $a0, main_menu
	syscall
	
	li $v0, 5
	syscall
	move $t0, $v0
	
	blt $t0, 1, inv_choice
	bgt $t0, 5, inv_choice
	beq $t0, 1, add_customer
	beq $t0, 2, display_customer
	beq $t0, 3, update_balance
	beq $t0, 4, delete_customer
	beq $t0, 5, exit
	
	
add_customer: # Adds customer the DBMS

	li $v0, 4 # Get ID from user
	la $a0, ent_id
	syscall
	li $v0, 5
	syscall
	move $t0, $v0
	
	li $v0, 4 # Get name from user
	la $a0, ent_name
	syscall
	li $v0, 8
	la $a0, str_name
	li $a1, 100
	syscall
	move $t1, $v0
	
	li $v0, 4 # Get balance from user
	la $a0, ent_bal
	syscall
	li $v0, 5
	syscall
	move $t2, $v0

	move $a0, $t0 ##########################
	la $a1, array_of_cust
	li $a2, 0
	addi $sp, $sp, -8 
	sw $t0, 0($sp)
	sw $t1, 4($sp)
	jal check_if_exists_loop_I # Checks if ID in the customers list
	lw $t0, 0($sp)
	lw $t1, 4($sp)
	addi $sp, $sp, 8 ########################
	
	move $a0, $t0
	beq $v0, 1, ID_exists # returns to menu with error
	
	li $v0, 9 # Get space for new user
	li $a0, 108
	syscall
	move $t3, $v0
	
	la $a0, array_of_cust ##################
	move $a1, $t3
	li $a2, 0
	addi $sp, $sp, -4 
	sw $t0, 0($sp)
	jal insert_pointer_to_array_loop # Adds the pointer to the allocated address in the heap of the customer record to the array
	lw $t0, 0($sp)
	addi $sp, $sp, 4 #####################
	
	sw $t0, 0($t3) # Saves ID
	addi $sp, $sp, -4 #############
	sw $t0, 0($sp)
	la $a0, str_name
	addi $a1, $t3, 4
	li $a2, 0
	jal copy_str_loop # Switch places for string to save name
	lw $t0, 0($sp)
	addi $sp, $sp, 4 ##############
	sw $t2 104($t3) # Saves balance
	
	li $v0, 4
	la $a0, added_i
	syscall
	li $v0, 1
	move $a0, $t0
	syscall
	li $v0, 4
	la $a0, added_ii
	syscall
	
	j main
	
insert_pointer_to_array_loop: # Inserts the pointer to the array
	# $a0 - Address of customers in array | $a1 - Address of costumer record | $a2 - counter
	beq $a2, 10, main
	lw $t0, ($a0)
	beqz $t0, insert_pointer_to_array
	addi $a0, $a0, 4
	addi $a2, $a2, 1
	j insert_pointer_to_array_loop
	
insert_pointer_to_array: # Inserts pointer and returns to menu
	sw $a1, ($a0)
	j end_loop
	
check_if_exists_loop_I: # Checks if ID already exists in the DBMS
	# $a0 - ID to check | $a1 - Address of customers in array | $a2 - counter
	beq $a2, 10, false_exist
	lw $t0, ($a1)
	beqz $t0, check_if_exists_loop_II
	lw $t1, ($t0)
	beq $t1, $a0, true_exist
check_if_exists_loop_II:
	addi $a1, $a1, 4
	addi $a2, $a2, 1
	j check_if_exists_loop_I
	
true_exist: 
	li $v0, 1
	j end_loop

false_exist:
	li $v0, 0
	j end_loop
	
ID_exists: # Error: if ID already exist in DB
	# $a0 - ID of already exists
	move $t0, $a0
	li $v0, 4
	la $a0, err_exists_i
	syscall
	li $v0, 1
	move $a0, $t0
	syscall
	li $v0, 4
	la $a0, err_exists_ii
	syscall
	j main

copy_str_loop: # Gets addresses and counter and copy string from address to address
	# $a0 - Address of source | $a1 - Address of target | $a2 - counter
	beq $a2, 100, end_loop
	lb $t0, ($a0)
	beqz $t0, end_loop
	sb $t0, ($a1)
	addi $a0, $a0, 1
	addi $a1, $a1, 1
	addi $a2, $a2, 1
	j copy_str_loop
	
end_loop: # Returns to caller
	jr $ra
	
	
display_customer: # Displays customer info by ID
	li $v0, 4 # Get ID from user
	la $a0, ent_id
	syscall
	li $v0, 5
	syscall
	move $a0, $v0
	la $a1, array_of_cust
	li $a2, 0
	jal display_cust_loop_i # Gets the index of the ID if exists
	
	beq $v0, -1, doesnt_exists # Checks if wasn't exists
	mul $t0, $v0, 4 # index jumps
	la $t1, array_of_cust
	add $t1, $t1, $t0 # fixed index in array
	
	lw $t2, ($t1)
	lw $a1, ($t2) # ID
	la $a2, 4($t2) # Name
	lw $a3, 104($t2) # Balance
	jal print_succ_info
	j main

print_str_no_newline: # Prints the name without new line after the print
	# $a2 - Address of a string to print
	lb $t0, ($a2)
	beq $t0, '\0', end_loop
	beq $t0, '\n', end_loop
	li $v0, 11
	move $a0, $t0
	syscall
	addi $a2, $a2, 1
	j print_str_no_newline

doesnt_exists: # Error: the ID doesnt exists
	move $t0, $a0
	li $v0, 4
	la $a0, err_exists_i
	syscall
	li $v0, 1
	move $a0, $t0
	syscall
	li $v0, 4
	la $a0, err_not_exists
	syscall
	j main	
	
display_cust_loop_i: # Returns the index of the id in the array
	# $a0 - ID to check | $a1 - Address of customers in array | $a2 - counter
	beq $a2, 10, false_display
	lw $t0, ($a1)
	beqz $t0, display_cust_loop_ii
	lw $t1, ($t0)
	beq $t1, $a0, true_display
display_cust_loop_ii: # Helper function to display_cust_loop_i
	addi $a1, $a1, 4
	addi $a2, $a2, 1
	j display_cust_loop_i

true_display: # Returns index of exists ID in array
	move $v0, $a2
	j end_loop

false_display: # Returns -1 because ID didn't found
	li $v0, -1
	j end_loop
	

update_balance: # Updates balance of user by ID
	li $v0, 4 # Get ID from user
	la $a0, ent_id
	syscall
	li $v0, 5
	syscall
	move $t0, $v0
	li $v0, 4 # Get new balance from user
	la $a0, ent_new_bal
	syscall
	li $v0, 5
	syscall
	move $t1, $v0
	move $a0, $t0
	la $a1, array_of_cust
	li $a2, 0
	
	addi $sp, $sp, -8 #######################
	sw $t0, 0($sp)
	sw $t1, 4($sp)
	jal display_cust_loop_i # Gets the index of the ID if exists
	lw $t0, 0($sp)
	lw $t1, 4($sp)
	addi $sp, $sp, 8 ######################
	
	
	beq $v0, -1, doesnt_exists # Checks if wasn't exists
	mul $t2, $v0, 4 # index jumps
	la $t3, array_of_cust
	add $t3, $t3, $t2 # fixed index in array
	
	lw $t4, ($t3)
	sw $t1, 104($t4)# Insert the new balance
	
	lw $a1, ($t4) # ID
	la $a2, 4($t4) # Name
	lw $a3, 104($t4) # Balance
	jal print_succ_info
	j main
	
print_succ_info:
	li $v0, 4
	la $a0, succ
	syscall # print success
	li $v0, 1
	move $a0, $a1
	syscall # print id
	li $v0, 4
	la $a0, comma
	syscall # print ,
	la $a1, 4($t4)##############
	addi $sp, $sp, -8
	sw $ra, 4($sp)
	sw $t0, 0($sp)
	jal print_str_no_newline # prints name without new line
	lw $t0, 0($sp)
	lw $ra, 4($sp)
	addi $sp, $sp, 8 ##################
	li $v0, 4
	la $a0, comma
	syscall # print ,
	li $v0, 1
	move $a0, $a3
	syscall # print balance
	li $v0, 4
	la $a0, enter
	syscall # prints enter
	jr $ra


delete_customer:
	li $v0, 4 # Get ID from user
	la $a0, ent_id
	syscall
	li $v0, 5
	syscall
	move $t0, $v0
	move $a0, $v0
	la $a1, array_of_cust
	li $a2, 0
	
	addi $sp, $sp, -4 #######################
	sw $t0, 0($sp)
	jal display_cust_loop_i # Gets the index of the ID if exists
	lw $t0, 0($sp)
	addi $sp, $sp, 4 ######################
	
	beq $v0, -1, doesnt_exists # Checks if wasn't exists
	
	mul $t1, $v0, 4 # index jumps
	la $t2, array_of_cust
	add $t2, $t2, $t1 # fixed index in array
	lw $t3, ($t2)
	
	sw $zero, ($t2)
	move $a0, $t3
	li $a1, 0
	jal deletation_of_record
	
	li $v0, 4
	la $a0, succ_cust
	syscall # print success
	li $v0, 1
	move $a0, $t0
	syscall # print id
	li $v0, 4
	la $a0, deleted
	syscall # print deleted
	
	j main
	
deletation_of_record: # Deletes the record by adress
	# $a0 - address of the record | $a1 - counter
	beq $a1, 27, end_loop
	sw $zero, ($a0)
	addi $a0, $a0, 4
	addi $a1, $a1, 1
	j deletation_of_record


inv_choice: # Error: chose number not between 1 - 5
	li $v0, 4
	la $a0, invalid_cho
	syscall
	
	j main


exit: # Shut down the program
	li $v0, 10
	syscall

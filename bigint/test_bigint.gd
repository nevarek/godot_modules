extends Node2D

func _ready() -> void:
    pass




#region testing
func test_parsing() -> void:
    var num = BigInt.from_string("123asdf999") # should fail to parse, defaults to zero
    if num.is_equal_to(BigInt.from_int(0)) == false:
        printerr("[testing]: parsing isn't working as expected!")

    var temp = PackedByteArray()
    temp.append(10)
    num = BigInt.from_byte_array_reversed(temp) # should error, "10" is not a digit
    if num.is_equal_to(BigInt.from_int(0)) == false:
        printerr("[testing]: parsing isn't working as expected!")


func test_div() -> void:
    var num1 = BigInt.from_string("100")
    var num2 = BigInt.from_string("40")
    var result = BigInt.divide(num1, num2) # expect 2
    var result2 = BigInt.mod(num1, num2) # expect 20
    print('first is: %s\nsecond is: %s\nresult is: \n\tq:%s \n\tr:%s' % [num1.as_string(), num2.as_string(), result.as_string(), result2.as_string()])
    print('')

    num1 = BigInt.from_string("30")
    num2 = BigInt.from_string("2")
    result = BigInt.divide(num1, num2) # expecting 15
    result2 = BigInt.mod(num1, num2) # expecting 0
    print('first is: %s\nsecond is: %s\nresult is: \n\tq:%s \n\tr:%s' % [num1.as_string(), num2.as_string(), result.as_string(), result2.as_string()])
    print('')

    num1 = BigInt.from_string("6624")
    num2 = BigInt.from_string("184")
    result = BigInt.divide(num1, num2) # expecting 36
    result2 = BigInt.mod(num1, num2) # expecting 0
    print('first is: %s\nsecond is: %s\nresult is: \n\tq:%s \n\tr:%s' % [num1.as_string(), num2.as_string(), result.as_string(), result2.as_string()])
    print('')

    num1 = BigInt.from_string("6624")
    num2 = BigInt.from_string("36")
    result = BigInt.divide(num1, num2) # expecting 184
    result2 = BigInt.mod(num1, num2) # expecting 0
    print('first is: %s\nsecond is: %s\nresult is: \n\tq:%s \n\tr:%s' % [num1.as_string(), num2.as_string(), result.as_string(), result2.as_string()])
    print('')

    num1 = BigInt.from_string("27670116110564327421")
    num2 = BigInt.from_string('3')
    result = BigInt.divide(num1, num2) # expecting 9223372036854775807
    var expect = BigInt.from_string("9223372036854775807")
    print('first is: %s\nsecond is: %s\nresult is: %s' % [num1.as_string(), num2.as_string(), result.as_string()])
    print('%s == %s ? %s' % [result.as_string(), expect.as_string(), result.is_equal_to(expect)])
    print('')

    num1 = BigInt.from_string('85070591730234615847396907784232501249')
    num2 = BigInt.from_int(BigInt.MAX_SIGNED_INT)
    result = BigInt.divide(num1, num2) # expecting 9223372036854775807
    expect = BigInt.from_string("9223372036854775807")
    print('first is: %s\nsecond is: %s\nresult is: %s' % [num1.as_string(), num2.as_string(), result.as_string()])
    print('%s == %s ? %s' % [result.as_string(), expect.as_string(), result.is_equal_to(expect)])
    print('')

    num1 = BigInt.from_string('10')
    num2 = BigInt.from_string('0')
    result = BigInt.divide(num1, num2) # div0
    print('first is: %s\nsecond is: %s\nresult is: %s' % [num1.as_string(), num2.as_string(), result.as_string()])
    print('')

func test_mult() -> void:
    var num1 = BigInt.from_string("5")
    var num2 = BigInt.from_string("17")
    var result = BigInt.multiply(num1, num2) # expecting 85
    print('first is: %s\nsecond is: %s\nresult is: %s' % [num1.as_string(), num2.as_string(), result.as_string()])
    print('')

    num1 = BigInt.from_string("36")
    num2 = BigInt.from_string("184")
    result = BigInt.multiply(num1, num2) # expecting 6624
    print('first is: %s\nsecond is: %s\nresult is: %s' % [num1.as_string(), num2.as_string(), result.as_string()])
    print('')

    num1 = BigInt.from_string("184")
    num2 = BigInt.from_string("36")
    result = BigInt.multiply(num1, num2) # expecting 6624
    print('first is: %s\nsecond is: %s\nresult is: %s' % [num1.as_string(), num2.as_string(), result.as_string()])
    print('')
    num1 = BigInt.from_int(BigInt.MAX_SIGNED_INT) # max is 9223372036854775807
    num2 = BigInt.from_string('3')
    result = BigInt.multiply(num1, num2) # expecting 27670116110564327421
    print('first is: %s\nsecond is: %s\nresult is: %s' % [num1.as_string(), num2.as_string(), result.as_string()])
    print('')

    var expect = BigInt.from_string('27670116110564327421')
    print(result.is_equal_to(expect))


    num1 = BigInt.from_int(BigInt.MAX_SIGNED_INT) # max is 9223372036854775807
    num2 = BigInt.from_string('9223372036854775807')
    result = BigInt.multiply(num1, num2) # expecting 85070591730234615847396907784232501249
    print('first is: %s\nsecond is: %s\nresult is: %s' % [num1.as_string(), num2.as_string(), result.as_string()])
    print('')

    expect = BigInt.from_string('85070591730234615847396907784232501249')
    print(result.is_equal_to(expect))


func test_sum() -> void:
    var num1 = BigInt.from_string("5")
    var num2 = BigInt.from_string("17")
    var sum = BigInt.add(num1, num2)
    print('first is: %s\nsecond is: %s\nsum is: %s' % [num1.as_string(), num2.as_string(), sum.as_string()])
    print('')

    num1 = BigInt.from_int(BigInt.MAX_SIGNED_INT) # max is 9223372036854775807
    num2 = BigInt.from_string('30')
    sum = BigInt.add(num1, num2) # expecting 9223372036854775837
    print('first is: %s\nsecond is: %s\nsum is: %s' % [num1.as_string(), num2.as_string(), sum.as_string()])
    print('')

    num1 = BigInt.from_int(BigInt.MAX_SIGNED_INT) # max is 9223372036854775807
    num2 = BigInt.from_string('9223372036854775807')
    sum = BigInt.add(num1, num2) # expecting 18446744073709551614
    print('first is: %s\nsecond is: %s\nsum is: %s' % [num1.as_string(), num2.as_string(), sum.as_string()])


func test_trim() -> void:
    var input =PackedByteArray()
    input.clear()
    input.append_array([0, 2, 2, 1, 0, 0, 0]) # 0221000 -> 0221 (or the number "1220")
    print(BigInt.trim_reversed_byte_array(input))

    input.clear()
    input.append_array([0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0])
    print(BigInt.trim_reversed_byte_array(input))

    input.clear()
    input.append_array([0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]) # 0000000 -> 0
    print(BigInt.trim_reversed_byte_array(input))


func test_comparators() -> void:
    var num1 = BigInt.from_string("5")
    var num2 = BigInt.from_string("17")

    print('first is: %s\nsecond is: %s' % [num1.as_string(), num2.as_string()])

    print('first > second? %s' % str(num1.is_greater_than(num2)))
    print('first < second? %s' % str(num1.is_less_than(num2)))
    print('first == second? %s' % str(num1.is_equal_to(num2)))
    print('')


    num1 = BigInt.from_string("0000001")
    num2 = BigInt.from_string("30000")
    print('first is: %s\nsecond is: %s' % [num1.as_string(), num2.as_string()])

    print('first > second? %s' % str(num1.is_greater_than(num2)))
    print('first < second? %s' % str(num1.is_less_than(num2)))
    print('first == second? %s' % str(num1.is_equal_to(num2)))
    print('')

    num1 = BigInt.from_string("10000")
    num2 = BigInt.from_string("300")
    print('first is: %s\nsecond is: %s' % [num1.as_string(), num2.as_string()])

    print('first > second? %s' % str(num1.is_greater_than(num2)))
    print('first < second? %s' % str(num1.is_less_than(num2)))
    print('first == second? %s' % str(num1.is_equal_to(num2)))
    print('')


    num1 = BigInt.from_string("300")
    num2 = BigInt.from_string("300")
    print('first is: %s\nsecond is: %s' % [num1.as_string(), num2.as_string()])

    print('first > second? %s' % str(num1.is_greater_than(num2)))
    print('first < second? %s' % str(num1.is_less_than(num2)))
    print('first == second? %s' % str(num1.is_equal_to(num2)))
    print('')


    num1 = BigInt.from_string("0003")
    num2 = BigInt.from_int(3)
    print('first is: %s\nsecond is: %s' % [num1.as_string(), num2.as_string()])

    print('first > second? %s' % str(num1.is_greater_than(num2)))
    print('first < second? %s' % str(num1.is_less_than(num2)))
    print('first == second? %s' % str(num1.is_equal_to(num2)))
    print('')


func test_difference() -> void:
    var num1 = BigInt.from_string("5")
    var num2 = BigInt.from_string("17")
    var difference = BigInt.subtract(num1, num2) # should error, return zero
    print('first is: %s\nsecond is: %s\ndifference is: %s' % [num1.as_string(), num2.as_string(), difference.as_string()])
    print('')

    num1 = BigInt.from_int(35)
    num2 = BigInt.from_string('30')
    difference = BigInt.subtract(num1, num2) # expecting 5
    print('first is: %s\nsecond is: %s\ndifference is: %s' % [num1.as_string(), num2.as_string(), difference.as_string()])
    print('')

    num1 = BigInt.from_int(1012435)
    num2 = BigInt.from_string('1012435')
    difference = BigInt.subtract(num1, num2) # expecting 0
    print('first is: %s\nsecond is: %s\ndifference is: %s' % [num1.as_string(), num2.as_string(), difference.as_string()])
    print('')

    print(difference.is_zero())
    print('')

    num1 = BigInt.from_int(123)
    num2 = BigInt.from_string('99')
    difference = BigInt.subtract(num1, num2) # expecting 24
    print('first is: %s\nsecond is: %s\ndifference is: %s' % [num1.as_string(), num2.as_string(), difference.as_string()])
    print('')


#endregion

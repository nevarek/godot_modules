extends RefCounted
class_name BigInt
###
# Big Integer Class
#   This class is designed to handle integers larger than signed integer max, which is (2^63 - 1) or
#   9223372036854775807.
#
#   - Extends RefCounted to remove necessary requirement to call Object.free() when no longer in use.
#   - Does not support negative integers.
#   - Does not support floating point division. Numbers are floored.
#   - Data is strictly immutable to avoid resizing during calculations.
#   - String is chosen as the data storage due to the limitations of primitives and implications for arrays
#   - Data is stored in reverse order, with the least-significant digit as the first element
#
#
# ##

# 64-bit signed integer values
const MAX_SIGNED_INT = 9223372036854775807
const MIN_SIGNED_INT = -9223372036854775808

var digit_data : PackedByteArray
var _digit_string : String:
    get:
        return self.as_string()


#region constructors
func _init() -> void:
    pass


static func from_string(p_string_number : String) -> BigInt:
    var new_number = BigInt.new()

    var _result = new_number.digit_data.resize(p_string_number.length())
    if _result != OK:
        printerr('failed to create BigInt: %s' % error_string(_result))
        return null

    for index in p_string_number.length():
        var digit = p_string_number[p_string_number.length() - 1 - index]
        if str(digit).is_valid_int() == false:
            printerr('[BigInt]: failed to create new BigInt. Digit "%s" found in given number parameter is not valid. Returning a zero integer.' % digit)
            return BigInt.from_int(0)

        new_number.digit_data[index] = int(digit)

    new_number.digit_data = trim_reversed_byte_array(new_number.digit_data)
    return new_number


static func from_byte_array_reversed(p_byte_array : PackedByteArray) -> BigInt:
    var new_number = BigInt.new()

    var temp_byte_array : PackedByteArray = p_byte_array

    # trim leading zeroes
    temp_byte_array = trim_reversed_byte_array(temp_byte_array)

    # attempt to size the array
    var _result = new_number.digit_data.resize(temp_byte_array.size())
    if _result != OK:
        printerr('failed to create BigInt: %s' % error_string(_result))
        return null

    # check the digit data awhile building the BigInt byte array
    for index in temp_byte_array.size():
        var digit = temp_byte_array[index]
        if digit >= 10 or digit < 0:
            printerr('[BigInt]: failed to create new BigInt. Digit "%s" found in given number parameter is not valid. Returning a zero integer.' % digit)
            return BigInt.from_int(0)

        new_number.digit_data[index] = int(digit)

    return new_number


static func from_int(p_integer : int) -> BigInt:
    var new_number = BigInt.new()

    var num_as_string = str(p_integer)

    var _result = new_number.digit_data.resize(num_as_string.length())
    if _result != OK:
        printerr('failed to create BigInt: %s' % error_string(_result))
        return null

    for index in num_as_string.length():
        var digit = num_as_string[num_as_string.length() - 1 - index]
        if str(digit).is_valid_int() == false:
            printerr('[BigInt]: failed to create new BigInt. Digit "%s" found in given number parameter is not valid. Returning a zero integer.' % digit)
            return BigInt.from_int(0)

        new_number.digit_data[index] = int(digit)

    return new_number
#endregion


#region member functions
func as_string() -> String:
    var output = ''

    for index in self.digit_data.size():
        output += str(self.digit_data[self.digit_data.size() - index - 1])

    return output

func length() -> int:
    return self.digit_data.size()
#endregion


#region utils
static func trim_reversed_byte_array(p_input_byte_array) -> PackedByteArray:
    # NOTE in this format, 1000 is written like 0001
    var result_byte_array = PackedByteArray()

    # seek to the first non-zero digit
    var _is_zero = true
    var first_non_zero_digit_index = p_input_byte_array.size() - 1
    for index in p_input_byte_array.size():
        var seeked_index = p_input_byte_array.size() - index - 1
        if p_input_byte_array[seeked_index] != 0:
            _is_zero = false
            first_non_zero_digit_index = seeked_index
            break

    # just a bunch of zeroes, return a single zero
    if (_is_zero and p_input_byte_array.size() > 1):
        result_byte_array.append(0)
        return result_byte_array

    result_byte_array.resize(first_non_zero_digit_index + 1)
    for index in first_non_zero_digit_index + 1:
        result_byte_array[index] = p_input_byte_array[index]

    return result_byte_array
#endregion


#region operand math
static func add(p_first : BigInt, p_second : BigInt) -> BigInt:
    var temp_sum : PackedByteArray = PackedByteArray()

    var max_digits : int = max(p_first.length(), p_second.length()) + 1
    temp_sum.resize(max_digits)
    var carry : int = 0

    for index in temp_sum.size():
        var first_value = p_first.digit_data[index] if index < p_first.length() else 0
        var second_value = p_second.digit_data[index] if index < p_second.length() else 0

        var digit_sum = first_value + second_value + carry

        if digit_sum >= 10:
            carry = 1
            digit_sum -= 10
        else:
            carry = 0

        temp_sum[index] = digit_sum

    var result = BigInt.from_byte_array_reversed(temp_sum)
    return result


static func subtract(p_first : BigInt, p_second : BigInt) -> BigInt:
    if p_second.is_greater_than(p_first):
        printerr('[BigInt]: subtraction failed: first argument must be smaller than the second. Negative numbers are not supported. Operation returning a zero integer.')
        return BigInt.from_int(0)

    var resulting_difference = PackedByteArray()
    resulting_difference.resize(p_first.length())

    var borrow = 0

    for index in resulting_difference.size():
        var first_value = p_first.digit_data[index]
        var second_value = p_second.digit_data[index] if index < p_second.length() else 0

        var difference_amount = 0

        if first_value < (second_value + borrow):
            difference_amount = (first_value + 10) - (second_value + borrow)
            borrow = 1
        else:
            difference_amount = first_value - second_value - borrow
            borrow = 0

        resulting_difference[index] = difference_amount

    var result = BigInt.from_byte_array_reversed(resulting_difference)
    return result


static func multiply(p_first : BigInt, p_second : BigInt) -> BigInt:
    if p_first.is_zero() or p_second.is_zero():
        return BigInt.from_int(0)

    var accumulator = PackedByteArray()
    var max_result_size = p_first.length() + p_second.length() + 1
    accumulator.resize(max_result_size);

    for i in p_second.length():
        var carry = 0
        var cursor_index = 0

        for j in p_first.length():
            carry += (p_first.digit_data[j] * p_second.digit_data[i] + accumulator[i + j])
            accumulator[i + j] = carry % 10
            carry /= 10
            cursor_index = j + 1

        if carry != 0:
            accumulator[i + cursor_index] = carry % 10

    var result = BigInt.from_byte_array_reversed(accumulator)
    return result


static func multiply_scalar(p_bigint : BigInt, p_scalar_value : int) -> BigInt:
    var scalar = BigInt.from_int(p_scalar_value)

    var result = BigInt.multiply(p_bigint, scalar)
    return result


static func add_scalar(p_bigint : BigInt, p_scalar_value : int) -> BigInt:
    var scalar = BigInt.from_int(p_scalar_value)

    var result = BigInt.add(p_bigint, scalar)
    return result


static func divide(p_first : BigInt, p_second : BigInt) -> BigInt:
    if p_second.is_zero():
       printerr('[BigInt]: Zero Division Error: Second argument (divisor) evaluated to be zero. Operation returning a zero integer.')
       return BigInt.from_int(0)


    var result = _divide_recursive(p_first, p_second)
    return result.quotient


static func _divide_recursive(p_first : BigInt, p_second : BigInt) -> Dictionary:
    # Use other functions over this one unless you know which result you need.
    # You likely won't need this, since the provided functions already exist:
    #     - `divide` returns the quotient
    #     - `mod` returns the remainder

    # NOTE since we are only using integers, this function can make assumptions
    # in the case of p_first < p_second, the result is zero with remainder p_first
    # NOTE uses recursion to calculate the resulting quotient
    #     - uses a dictionary to store both intermediate quotient and a remainder and final return

    var result = {
        quotient = BigInt.from_int(0),
        remainder = BigInt.from_int(0)
    }

    if p_first.is_less_than(p_second):
        result.quotient = BigInt.from_int(0)
        result.remainder = p_first
    else:
        var recursive_result = BigInt._divide_recursive(p_first, BigInt.multiply_scalar(p_second, 2))

        if recursive_result.remainder.is_less_than(p_second):
            result.quotient = BigInt.multiply_scalar(recursive_result.quotient, 2)
            result.remainder = recursive_result.remainder
        else:
            var _new_quotient = BigInt.multiply_scalar(recursive_result.quotient, 2)
            _new_quotient = BigInt.add_scalar(_new_quotient, 1)

            result.quotient = _new_quotient
            result.remainder = BigInt.subtract(recursive_result.remainder, p_second)

    return result


static func mod(p_first : BigInt, p_second : BigInt) -> BigInt:
    if p_second.is_zero():
       printerr('[BigInt]: division failed: second argument evaluated to be zero. Operation returning a zero integer.')
       return BigInt.from_int(0)

    var result = BigInt._divide_recursive(p_first, p_second)
    return result.remainder


#endregion


#region comparators
func is_equal_to(p_other : BigInt) -> bool:
    if self.length() != p_other.length(): return false

    for index in self.length():
       if self.digit_data[index] != p_other.digit_data[index]: return false

    return true


func is_not_equal_to(p_other : BigInt) -> bool:
    return !(self.is_equal_to(p_other))


func is_greater_than(p_other : BigInt) -> bool:
    if self.length() > p_other.length(): return true
    if self.length() < p_other.length(): return false

    # assumption: same number of digits
    var num_digits = self.length()
    for index in num_digits:
        if self.digit_data[num_digits - index - 1] > p_other.digit_data[num_digits - index - 1] : return true
        elif self.digit_data[num_digits - index - 1] < p_other.digit_data[num_digits - index - 1]: return false

    # assumption: they are equal
    return false


func is_greater_or_equal_to(p_other : BigInt) -> bool:
    return (self.is_greater_than(p_other) || self.is_equal_to(p_other))


func is_less_than(p_other : BigInt) -> bool:
    return !(self.is_greater_or_equal_to(p_other))


func is_less_or_equal_to(p_other : BigInt) -> bool:
    return !(self.is_greater_than(p_other))


func is_zero() -> bool:
    return self.is_equal_to(BigInt.from_int(0))

#endregion

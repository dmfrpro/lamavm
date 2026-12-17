import struct


def i32(*values):
    return b"".join(struct.pack("<i", value) for value in values)


def instruction(opcode, *operands):
    return bytes([opcode]) + i32(*operands)


def begin(arguments=0, locals_=0):
    return instruction(0x52, arguments, locals_)


def const(value):
    return instruction(0x10, value)


def unit(code, strings=b"write\0"):
    return b"LaMa" + i32(1, len(strings), 0, 0, 0) + strings + code


CASES = {}


def case(name, expected, upstream_error=None):
    def register(make_unit):
        CASES[name] = (make_unit, expected, upstream_error)
        return make_unit

    return register


@case("non_tail_ret_returns_value", b"1\n", "Not yet supported opcode 0x17")
def _():
    code = (
        begin()
        + instruction(0x56, 28, 0)
        + instruction(0x56, -1, 1)
        + b"\x16"
        + begin()
        + const(1)
        + b"\x17\xff"
    )
    return unit(code)


@case("entry_argument_is_initialized", b"0\n")
def _():
    code = begin(1) + instruction(0x22, 0) + instruction(0x56, -1, 1) + b"\x16\xff"
    return unit(code)


@case(
    "variadic_builtin_accepts_zero_arguments",
    b"",
    "Undefined external function: .array",
)
def _():
    code = begin() + instruction(0x56, -1, 0) + b"\x16\xff"
    return unit(code, strings=b".array\0")

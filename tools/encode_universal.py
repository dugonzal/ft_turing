#!/usr/bin/env python3
"""Codifica la maquina 1 en la cinta que entiende res/universal.json.

El formato esta descrito en README.md, seccion 9: ancla '*', tabla de cuatro
simbolos, un bloque por estado con ancla/digito/flag y cinco registros de tres
celdas, '#' y la cinta simulada con cuatro celdas de margen.
"""

import argparse
import json
import pathlib

M1_PATH = pathlib.Path(__file__).resolve().parents[1] / "res" / "unary_sum.json"
CODES = ("p", "q", "r", "s")
MARKED = {"p": "P", "q": "Q", "r": "R", "s": "S", "z": "T"}
MOVE = {"LEFT": "<", "RIGHT": ">"}


def _machine():
    return json.loads(M1_PATH.read_text())


def state_digit(state, machine):
    return str(machine["states"].index(state))


def record(rule, machine):
    """Un registro [escritura][movimiento][destino], o 000 si no hay regla."""
    if rule is None:
        return "000"
    blank = machine["blank"]
    nonblank = [s for s in machine["alphabet"] if s != blank]
    write = "-" if rule["write"] == blank else CODES[nonblank.index(rule["write"])]
    return write + MOVE[rule["action"]] + state_digit(rule["to_state"], machine)


def encode(inp, drop_seek_1=False):
    machine = _machine()
    alphabet = machine["alphabet"]
    blank = machine["blank"]
    states = machine["states"]
    nonblank = [s for s in alphabet if s != blank]

    if len(states) > 4 or len(nonblank) > 4:
        raise ValueError("la universal acepta hasta 4 estados y 4 simbolos no blancos")
    for char in inp:
        if char not in alphabet or char == blank:
            raise ValueError(f"simbolo no valido en la entrada: {char!r}")

    transitions = machine["transitions"]
    blocks = ""
    for state in states:
        anchor = "O" if state == machine["initial"] else "@"
        flag = "1" if state in machine["finals"] else "0"
        rules = transitions.get(state, [])
        fields = ""
        for index, code in enumerate(CODES):
            symbol = nonblank[index] if index < len(nonblank) else None
            rule = next((r for r in rules if r["read"] == symbol), None) if symbol else None
            if drop_seek_1 and state == machine["initial"] and index == 0:
                rule = None
            fields += record(rule, machine)
        blank_rule = next((r for r in rules if r["read"] == blank), None)
        fields += record(blank_rule, machine)
        blocks += anchor + state_digit(state, machine) + flag + fields

    tape = "".join(CODES[nonblank.index(char)] for char in inp)
    tape = MARKED[tape[0]] + tape[1:] if tape else MARKED["z"]
    return "*" + "".join(CODES) + blocks + "#" + "zzzz" + tape


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--drop-seek-1", action="store_true", help="quita la regla (seek, 1)")
    parser.add_argument("input", help="entrada de la maquina 1 (por ejemplo '11+11')")
    args = parser.parse_args(argv)
    print(encode(args.input, drop_seek_1=args.drop_seek_1))


if __name__ == "__main__":
    main()

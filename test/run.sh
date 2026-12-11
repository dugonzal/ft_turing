#!/usr/bin/env bash
# Verificacion de las maquinas de res/: casos positivos, negativos y bordes.
# El subject pide que las cinco maquinas esten "presentes y verificadas"; esto es
# esa verificacion, ejecutable y no una frase.
#
# Los casos viven en test/cases.txt, no aqui: anadir una prueba es anadir una
# linea ahi, donde se leen todos juntos. Este script solo los recorre uno a uno.
#
#   uso: test/run.sh [ejecutable]
set -u

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
cd "$ROOT"

CASES_FILE="$HERE/cases.txt"
BIN="${1:-./ft_turing}"

# Sin una barra, la shell lo buscaria en el PATH y podria ejecutar otro
# ft_turing: aqui siempre es el de este repositorio.
if [ "${BIN#*/}" = "$BIN" ]; then BIN="./$BIN"; fi

CASES=0
FAILS=0

if [ ! -x "$BIN" ]; then
  echo "test/run.sh: '$BIN' no es ejecutable (¿make?)" >&2
  exit 2
fi
if [ ! -r "$CASES_FILE" ]; then
  echo "test/run.sh: no encuentro los casos en $CASES_FILE" >&2
  exit 2
fi

fail() {
  printf 'FAIL %-18s %-12s %s\n' "$1" "$2" "$3"
  FAILS=$((FAILS + 1))
}

# Como se lee el veredicto de la linea "tape:" de la salida. Con if/elif en vez
# de case a proposito: el token del toplevel no puede aparecer en lo entregado.
verdict_of() {
  local tape="$1" measure="$2"
  if [ "$measure" = "sim" ]; then
    # La universal deja la cinta simulada a la derecha del "#". Los codigos
    # p/q vuelven a ser los simbolos de la maquina 1, y el blanco, que es "." sin
    # marcar o "T" marcado, se quita.
    printf '%s' "$tape" \
      | sed 's/.*#//' | sed 's/<[^>]*>//g' \
      | tr -d '.zT' | tr 'pP' '11' | tr 'qQ' '++'
  elif [ "$measure" = "last" ]; then
    printf '%s' "$tape" | sed 's/<[^>]*>//g' | tr -d '.' | tail -c 1
  elif [ "$measure" = "ones" ]; then
    printf '%s' "$tape" | tr -cd '1' | wc -c | tr -d ' '
  elif [ "$measure" = "sim_ones" ]; then
    # La universal: cuantos unos quedan en la cinta SIMULADA (a la derecha del
    # "#"). Con las cintas largas el veredicto literal serian 128 caracteres.
    printf '%s' "$tape" | sed 's/.*#//' | tr -cd 'pP' | wc -c | tr -d ' '
  elif [ "$measure" = "enigma" ]; then
    # La enigma deja el criptograma antes del "#" y las posiciones detras.
    printf '%s' "$tape" | sed 's/<[^>]*>//g' | sed 's/#.*//' | tr -d '.'
  else
    return 1
  fi
}

# run <maquina> <entrada> <status> <medida> <veredicto> <etiqueta>
check_run() {
  local json="$1" input="$2" want_status="$3" measure="$4" want="$5" label="$6"
  local out status tape got
  CASES=$((CASES + 1))
  out="$("$BIN" "$json" "$input" 2>&1)"
  status="$(printf '%s\n' "$out" | sed -n 's/^status: //p')"
  tape="$(printf '%s\n' "$out" | sed -n 's/^tape: //p')"
  got="$(verdict_of "$tape" "$measure")"

  if [ "$status" != "$want_status" ]; then
    fail "$(basename "$json")" "$label" "status=${status:-<none>} (se esperaba $want_status)"
  elif [ "$got" != "$want" ]; then
    fail "$(basename "$json")" "$label" "veredicto=${got:-<vacio>} (se esperaba $want)"
  else
    printf 'ok   %-18s %-12s %s/%s\n' "$(basename "$json")" "$label" "$status" "$got"
  fi
}

# error <maquina> <entrada> <fragmento esperado> <etiqueta>
check_error() {
  local json="$1" input="$2" want="$3" label="$4"
  local out rc
  CASES=$((CASES + 1))
  out="$("$BIN" "$json" "$input" 2>&1)"
  rc=$?
  if [ "$rc" -eq 0 ]; then
    fail "$(basename "$json")" "$label" "deberia fallar con \"$want\", pero salio con 0"
  elif ! printf '%s' "$out" | grep -q "$want"; then
    fail "$(basename "$json")" "$label" "el mensaje no dice \"$want\". Dice: $(printf '%s' "$out" | tail -n 1)"
  else
    printf 'ok   %-18s %-12s error: %s\n' "$(basename "$json")" "$label" "$want"
  fi
}

# flag <argumentos> <codigo esperado> <etiqueta>
# Los argumentos van separados por espacios; vacio significa ninguno, para poder
# probar que sin argumentos tambien sale con error y no revienta.
check_flag() {
  local args="$1" want_rc="$2" label="${3:-$1}" out rc
  local -a argv=()
  CASES=$((CASES + 1))
  read -ra argv <<< "$args"
  out="$("$BIN" "${argv[@]}" >/dev/null 2>&1)"
  rc=$?
  if [ "$rc" -ne "$want_rc" ]; then
    fail "cli" "$label" "codigo $rc (se esperaba $want_rc)"
  else
    printf 'ok   %-18s %-12s sale con %s\n' "cli" "$label" "$rc"
  fi
}

# --- el recorrido, un caso por linea del fichero --------------------------------

while IFS='|' read -r tipo maquina entrada estado medida veredicto etiqueta; do
  # Ignorar lineas en blanco y comentarios. Se mira el primer caracter en vez de
  # un case para no necesitar el token del toplevel, prohibido en lo entregado.
  if [ -z "$tipo" ] || [ "${tipo:0:1}" = "#" ]; then continue; fi

  if [ "$tipo" = "section" ]; then
    printf '\n# %s\n' "$maquina"
    continue
  fi

  if [ -z "$etiqueta" ]; then etiqueta="$entrada"; fi

  # Una entrada que empieza por "@" se lee de un fichero: las de la universal
  # ocupan tres lineas de terminal y no caben legibles aqui.
  if [ "${entrada#@}" != "$entrada" ]; then
    entrada_file="${entrada#@}"
    if [ ! -r "$entrada_file" ]; then
      fail "$tipo" "$entrada_file" "no se puede leer la entrada"
      continue
    fi
    entrada="$(cat "$entrada_file")"
  fi

  if [ "$tipo" = "run" ]; then
    check_run "$maquina" "$entrada" "$estado" "$medida" "$veredicto" "$etiqueta"
  elif [ "$tipo" = "error" ]; then
    check_error "$maquina" "$entrada" "$medida" "$etiqueta"
  elif [ "$tipo" = "flag" ]; then
    check_flag "$maquina" "$entrada" "$veredicto"
  else
    fail "?" "$tipo" "tipo de caso desconocido"
  fi
done < "$CASES_FILE"

printf '\n%s casos, %s fallos\n' "$CASES" "$FAILS"
[ "$FAILS" -eq 0 ]

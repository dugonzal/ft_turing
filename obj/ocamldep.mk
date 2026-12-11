obj/cli.cmo : \
    obj/type.cmo \
    obj/render.cmo \
    obj/print.cmo \
    obj/parse.cmo \
    obj/executor.cmo \
    obj/constant.cmo
obj/cli.cmx : \
    obj/type.cmx \
    obj/render.cmx \
    obj/print.cmx \
    obj/parse.cmx \
    obj/executor.cmx \
    obj/constant.cmx
obj/constant.cmo :
obj/constant.cmx :
obj/executor.cmo : \
    obj/type.cmo \
    obj/tape.cmo
obj/executor.cmx : \
    obj/type.cmx \
    obj/tape.cmx
obj/main.cmo : \
    obj/cli.cmo
obj/main.cmx : \
    obj/cli.cmx
obj/parse.cmo : \
    obj/type.cmo \
    obj/constant.cmo
obj/parse.cmx : \
    obj/type.cmx \
    obj/constant.cmx
obj/print.cmo : \
    obj/constant.cmo
obj/print.cmx : \
    obj/constant.cmx
obj/render.cmo : \
    obj/type.cmo \
    obj/tape.cmo \
    obj/executor.cmo
obj/render.cmx : \
    obj/type.cmx \
    obj/tape.cmx \
    obj/executor.cmx
obj/tape.cmo : \
    obj/type.cmo
obj/tape.cmx : \
    obj/type.cmx
obj/type.cmo :
obj/type.cmx :

# Makefile du projet Little Ada
# Usage :
#   make        -> compile l'exécutable dans bin/little_ada
#   make clean  -> supprime les fichiers générés et compilés
#   make test   -> lance l'exécutable sur toutes les entrées

OCAMLC    = ocamlc
OCAMLLEX  = ocamllex
OCAMLYACC = ocamlyacc

SRC = src
BIN = bin
OBJS = $(SRC)/ast.cmo \
       $(SRC)/parser.cmo \
       $(SRC)/lexer.cmo \
       $(SRC)/print_consts.cmo \
       $(SRC)/check_scope.cmo \
       $(SRC)/check_modes.cmo \
       $(SRC)/check_types.cmo \
       $(SRC)/main.cmo

TARGET = $(BIN)/little_ada

.PHONY: all clean test

all: $(TARGET)

$(TARGET): $(OBJS)
	mkdir -p $(BIN)
	$(OCAMLC) -o $@ $(OBJS)

# Règles génériques
$(SRC)/%.cmo: $(SRC)/%.ml
	$(OCAMLC) -c -I $(SRC) -o $@ $<

$(SRC)/%.cmi: $(SRC)/%.mli
	$(OCAMLC) -c -I $(SRC) -o $@ $<

# Génération du parseur et du lexeur
$(SRC)/parser.ml: $(SRC)/parser.mly
	$(OCAMLYACC) $(SRC)/parser.mly

$(SRC)/parser.mli: $(SRC)/parser.ml

$(SRC)/lexer.ml: $(SRC)/lexer.mll
	$(OCAMLLEX) $(SRC)/lexer.mll

# Dépendances entre modules
$(SRC)/parser.cmi:       $(SRC)/ast.cmo
$(SRC)/parser.cmo:       $(SRC)/ast.cmo $(SRC)/parser.cmi
$(SRC)/lexer.cmo:        $(SRC)/ast.cmo $(SRC)/parser.cmi
$(SRC)/print_consts.cmo: $(SRC)/ast.cmo
$(SRC)/check_scope.cmo:  $(SRC)/ast.cmo
$(SRC)/check_modes.cmo:  $(SRC)/ast.cmo
$(SRC)/check_types.cmo:  $(SRC)/ast.cmo
$(SRC)/main.cmo:         $(SRC)/ast.cmo $(SRC)/parser.cmi $(SRC)/lexer.cmo \
                         $(SRC)/print_consts.cmo $(SRC)/check_scope.cmo \
                         $(SRC)/check_modes.cmo $(SRC)/check_types.cmo

# Nettoyage (conserve le dossier bin/)
clean:
	rm -f $(SRC)/*.cmo $(SRC)/*.cmi $(SRC)/parser.ml $(SRC)/parser.mli \
	      $(SRC)/parser.output $(SRC)/lexer.ml $(TARGET)

test: all
	@echo "--- Tests OK (devraient tous passer) ---"
	@for f in tests/src/testsFiles/OK/*; do \
		out=$$(./$(TARGET) "$$f" > /dev/null 2>&1 ; echo $$?); \
		if [ "$$out" = "0" ]; then echo "  OK    $$(basename "$$f")"; \
		else echo "  ECHEC $$(basename "$$f") (rc=$$out)"; fi; \
	done
	@echo "--- Tests KO (devraient tous échouer) ---"
	@for f in tests/src/testsFiles/KO/*; do \
		out=$$(./$(TARGET) "$$f" > /dev/null 2>&1 ; echo $$?); \
		if [ "$$out" != "0" ]; then echo "  REJET $$(basename "$$f") (rc=$$out)"; \
		else echo "  FAUX POSITIF $$(basename "$$f")"; fi; \
	done 
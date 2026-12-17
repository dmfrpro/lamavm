#ifndef LAMA_VM_BUILTINS_H
#define LAMA_VM_BUILTINS_H

#include "vm.h"

struct builtin {
	const char *name;
	int32_t arity;

	aint (*fn)(aint *, int);
};

const struct builtin *builtin_find(const char *name);

#endif

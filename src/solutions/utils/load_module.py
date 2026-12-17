
import importlib.util
from importlib.machinery import ModuleSpec
import os
import secrets
import string
import sys


def generate_symbol(length: int = 32, prefix: str = "gensym_") -> str:
    """
    generates a fairly unique symbol, used to make a module name,
    used as a helper function for load_module

    :return: generated symbol
    """
    alphabet = string.ascii_uppercase + string.ascii_lowercase + string.digits
    symbol = "".join([secrets.choice(alphabet) for _ in range(length)])

    return prefix + symbol


def load_module(source: os.PathLike, module_name: str | None = None):
    """
    reads file source and loads it as a module

    :param source: file to load
    :param module_name: name of module to register in sys.modules
    :return: loaded module
    """

    if module_name is None:
        module_name = generate_symbol()

    spec = importlib.util.spec_from_file_location(module_name, source)

    if isinstance(spec, ModuleSpec):
        module = importlib.util.module_from_spec(spec)
        sys.modules[module_name] = module
        if spec.loader is not None:
            spec.loader.exec_module(module)
        return module
    raise ValueError(f"Module {source} not found")
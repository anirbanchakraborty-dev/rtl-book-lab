"""The timer's registers in pyuvm's register layer, with the parts that pyuvm leaves to its user."""

import logging
import tomllib

import cocotb
import pyuvm
from apb_vc import ApbItem
from pyuvm._reg.uvm_reg import uvm_reg
from pyuvm._reg.uvm_reg_adapter import uvm_reg_adapter
from pyuvm._reg.uvm_reg_block import uvm_reg_block
from pyuvm._reg.uvm_reg_field import uvm_reg_field
from pyuvm._reg.uvm_reg_model import (
    uvm_access_e,
    uvm_endianness_e,
    uvm_predict_e,
    uvm_status_e,
)


# listing:adapter
class ApbAdapter(uvm_reg_adapter):
    def reg2bus(self, rw):
        return ApbItem(rw.kind == uvm_access_e.UVM_WRITE, rw.addr, rw.data)

    def bus2reg(self, item, rw):
        rw.kind = uvm_access_e.UVM_WRITE if item.write else uvm_access_e.UVM_READ
        rw.addr, rw.data = item.address, item.data
        rw.status = uvm_status_e.UVM_NOT_OK if item.error else uvm_status_e.UVM_IS_OK
# end:adapter


# listing:predictor
class ApbPredictor(pyuvm.uvm_subscriber):
    """Tells the register model about every transfer that the monitor has seen."""

    map = None  # the test sets it

    def write(self, item):
        register = self.map.get_reg_by_offset(item.address, not item.write)
        if register is None or item.error:
            return
        kind = uvm_predict_e.UVM_PREDICT_WRITE if item.write else uvm_predict_e.UVM_PREDICT_READ
        register.predict(item.data, kind=kind, map=self.map)
# end:predictor


# listing:door
class DoorRegister(uvm_reg):
    """A register with a back door: its fields can be reached inside the design."""

    def configure_door(self, signals):
        self.signals = signals  # field name -> path of a signal below the top of the design

    def handle(self, field):
        handle = cocotb.top
        for name in self.signals[field.get_name()].split("."):
            handle = getattr(handle, name)
        return handle

    async def peek(self):
        value = 0
        for field in self.get_fields():
            value |= int(self.handle(field).value) << field.get_lsb_pos()
        self.predict(value)
        return uvm_status_e.UVM_IS_OK, value

    async def poke(self, value):
        for field in self.get_fields():
            self.handle(field).value = value >> field.get_lsb_pos() & field.get_mask()
        self.predict(value)
        return uvm_status_e.UVM_IS_OK
# end:door


# listing:block
class TimerBlock(uvm_reg_block):
    """Builds the registers from the description of the chapter on register models."""

    def build(self, description):
        self.map = self.create_map("map", 0, 4, uvm_endianness_e.UVM_LITTLE_ENDIAN)
        for entry in tomllib.loads(description.read_text())["register"]:
            register = DoorRegister(entry["name"], 32)
            register.configure(self)
            register.configure_door({f["name"]: f["signal"] for f in entry["fields"] if "signal" in f})
            for f in entry["fields"]:
                high, low = f["bits"]
                uvm_reg_field(f["name"]).configure(
                    register, high - low + 1, low, f["access"], volatile=entry.get("changes", False),
                    reset=f["reset"], has_reset=True, is_rand=True, individually_accessible=True)
            self.map.add_reg(register, entry["address"], "RW")
            setattr(self, entry["name"], register)
        self.lock_model()
# end:block


# listing:complaints
class Complaints(logging.Handler):
    """Collects the errors of the register layer, which only writes them into the log."""

    def __init__(self):
        super().__init__(logging.ERROR)
        self.texts = []

    def emit(self, record):
        self.texts.append(record.getMessage())
# end:complaints

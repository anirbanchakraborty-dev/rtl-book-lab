"""An APB agent for pyuvm that knows no design.

A testbench makes an ApbConfig for each bus, hands it to an ApbAgent, and uses agent.bus.
"""

# listing:names
from .agent import ApbAgent, ApbBus
from .checker import ApbChecker
from .config import ApbConfig
from .item import ApbItem
from .parts import ApbCoverage, ApbDriver, ApbMonitor

__all__ = [
    "ApbAgent", "ApbBus", "ApbChecker", "ApbConfig",
    "ApbCoverage", "ApbDriver", "ApbItem", "ApbMonitor",
]
# end:names

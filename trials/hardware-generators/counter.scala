//> using scala 2.13.18
//> using dep org.chipsalliance::chisel:7.17.0
//> using plugin org.chipsalliance:::chisel-plugin:7.17.0
//> using options -unchecked -deprecation -feature -Ymacro-annotations

// A 2-bit counter with a synchronous reset and an enable, in Chisel.
import chisel3._
import _root_.circt.stage.ChiselStage

// RawModule has no built-in ports, so clk and rst can carry those names.
class Counter extends RawModule {
  override def desiredName = "counter"

  val clk = IO(Input(Clock()))
  val rst = IO(Input(Bool()))
  val en = IO(Input(Bool()))
  val count = IO(Output(UInt(2.W)))

  withClockAndReset(clk, rst) {
    val value = RegInit(0.U(2.W))
    when(en) {
      value := value + 1.U
    }
    count := value
  }
}

object Main extends App {
  val text = ChiselStage.emitSystemVerilog(
    new Counter,
    firtoolOpts = Array(
      "-disable-all-randomization",
      "-strip-debug-info",
      "-default-layer-specialization=enable"
    )
  )
  java.nio.file.Files.writeString(java.nio.file.Paths.get(args(0)), text)
}

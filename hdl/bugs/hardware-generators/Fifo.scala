//> using scala 2.13.18
//> using dep org.chipsalliance::chisel:7.17.0
//> using plugin org.chipsalliance:::chisel-plugin:7.17.0

import chisel3._
import chisel3.util.log2Ceil
import circt.stage.ChiselStage

// The pointer never returns to zero by itself.
// listing:fifo
class Fifo(depth: Int, width: Int) extends RawModule {
  override def desiredName = s"chisel_fifo_${depth}x$width"

  val clk       = IO(Input(Clock()))
  val rst       = IO(Input(Bool()))
  val in_valid  = IO(Input(Bool()))
  val in_ready  = IO(Output(Bool()))
  val in_data   = IO(Input(UInt(width.W)))
  val out_valid = IO(Output(Bool()))
  val out_ready = IO(Input(Bool()))
  val out_data  = IO(Output(UInt(width.W)))
  val count     = IO(Output(UInt(log2Ceil(depth + 1).W)))

  withClockAndReset(clk, rst) {
    val mem    = Mem(depth, UInt(width.W))
    val wrPtr  = RegInit(0.U(log2Ceil(depth).W))
    val rdPtr  = RegInit(0.U(log2Ceil(depth).W))
    val inside = RegInit(0.U(log2Ceil(depth + 1).W))

    def next(ptr: UInt) = ptr + 1.U

    in_ready  := inside =/= depth.U
    out_valid := inside =/= 0.U
    out_data  := mem(rdPtr)
    count     := inside

    val write = in_valid && in_ready
    val read  = out_valid && out_ready
    when(write) {
      mem(wrPtr) := in_data
      wrPtr      := next(wrPtr)
    }
    when(read) { rdPtr := next(rdPtr) }
    when(write && !read) { inside := inside + 1.U }
    when(read && !write) { inside := inside - 1.U }
  }
}
// end:fifo

// listing:main
object Main extends App {
  for (size <- args) {
    val Array(depth, width) = size.split("x").map(_.toInt)
    ChiselStage.emitSystemVerilogFile(
      new Fifo(depth, width),
      firtoolOpts = Array(
        "-disable-all-randomization",
        "--lowering-options=disallowLocalVariables"  // which Icarus Verilog does not read
      )
    )
  }
}
// end:main

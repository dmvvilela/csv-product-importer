import { Transform, TransformCallback } from 'stream';

/**
 * Strips a UTF-8 BOM (0xEF 0xBB 0xBF) from the first chunk of a stream.
 * Some CSV exports (e.g. Excel) prepend a BOM that breaks header parsing.
 */
export class BomStripper extends Transform {
  private firstChunk = true;

  _transform(
    chunk: Buffer,
    _encoding: BufferEncoding,
    callback: TransformCallback,
  ): void {
    if (this.firstChunk) {
      this.firstChunk = false;
      if (chunk[0] === 0xef && chunk[1] === 0xbb && chunk[2] === 0xbf) {
        chunk = chunk.subarray(3);
      }
    }
    this.push(chunk);
    callback();
  }
}

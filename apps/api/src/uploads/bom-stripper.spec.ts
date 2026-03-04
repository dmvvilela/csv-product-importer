import { Readable } from 'stream';
import { BomStripper } from './bom-stripper';

function streamToBuffer(readable: Readable): Promise<Buffer> {
  return new Promise((resolve, reject) => {
    const chunks: Buffer[] = [];
    readable.on('data', (chunk: Buffer) => chunks.push(chunk));
    readable.on('end', () => resolve(Buffer.concat(chunks)));
    readable.on('error', reject);
  });
}

describe('BomStripper', () => {
  it('strips a UTF-8 BOM from the first chunk', async () => {
    const bom = Buffer.from([0xef, 0xbb, 0xbf]);
    const content = Buffer.from('name;price;expiration\n');
    const input = Readable.from([Buffer.concat([bom, content])]);

    const result = await streamToBuffer(input.pipe(new BomStripper()));

    expect(result.toString()).toBe('name;price;expiration\n');
    expect(result[0]).not.toBe(0xef);
  });

  it('passes through data unchanged when no BOM is present', async () => {
    const content = 'name;price;expiration\n';
    const input = Readable.from([Buffer.from(content)]);

    const result = await streamToBuffer(input.pipe(new BomStripper()));

    expect(result.toString()).toBe(content);
  });

  it('only strips BOM from the first chunk, not subsequent chunks', async () => {
    const bom = Buffer.from([0xef, 0xbb, 0xbf]);
    const firstChunk = Buffer.concat([bom, Buffer.from('row1\n')]);
    // Second chunk also starts with BOM bytes — should NOT be stripped
    const secondChunk = Buffer.concat([bom, Buffer.from('row2\n')]);
    const input = Readable.from([firstChunk, secondChunk]);

    const result = await streamToBuffer(input.pipe(new BomStripper()));

    expect(result.toString()).toBe(`row1\n${bom.toString()}row2\n`);
  });

  it('handles an empty stream', async () => {
    const input = Readable.from([]);

    const result = await streamToBuffer(input.pipe(new BomStripper()));

    expect(result.length).toBe(0);
  });
});

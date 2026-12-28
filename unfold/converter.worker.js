// Converts one STEP file, then the page terminates this worker. That is how
// cancelling works and how all CAD kernel memory is given back.
importScripts('stepconv.js');

// Fast content hash (cyrb53 style) so the same file is recognised next time.
async function hashFile(file) {
  let a = 0xdeadbeef, b = 0x41c6ce57;
  for (let pos = 0; pos < file.size; pos += 4 << 20) {
    const bytes = new Uint8Array(await file.slice(pos, pos + (4 << 20)).arrayBuffer());
    for (let i = 0; i < bytes.length; i++) {
      a = Math.imul(a ^ bytes[i], 2654435761);
      b = Math.imul(b ^ bytes[i], 1597334677);
      a ^= a >>> 15;
      b ^= b >>> 13;
    }
  }
  const hex = (n) => (n >>> 0).toString(16).padStart(8, '0');
  return hex(a) + hex(b) + '-' + file.size;
}

let job;
onmessage = async ({ data }) => {
  try {
    if (data.type === 'hash') {
      job = data;
      const head = new TextDecoder('latin1').decode(await job.file.slice(0, 1024).arrayBuffer());
      if (!head.includes('ISO-10303-21')) throw new Error('STEP(.stp/.step) 파일이 아닙니다');
      postMessage({ type: 'hash', hash: await hashFile(job.file) });
      return;
    }
    postMessage({ type: 'progress', text: '변환 엔진 준비 중…' });
    const m = await createConverter({ wasmBinary: data.wasm, print() {}, printErr() {} });
    // The file is read straight from disk instead of being copied into memory.
    m.FS.mkdir('/in');
    m.FS.mount(m.WORKERFS, { blobs: [{ name: 'model.stp', data: job.file }] }, '/in');
    const error = m.ccall('convertFile', 'string', ['string', 'string', 'number'], ['/in/model.stp', '/out.stv', job.quality]);
    if (error) throw new Error(error);
    const { buffer } = m.FS.readFile('/out.stv');
    postMessage({ type: 'done', buffer }, [buffer]);
  } catch (e) {
    const memory = e instanceof WebAssembly.RuntimeError || e instanceof RangeError;
    postMessage({ type: 'error', text: memory ? "메모리가 부족합니다. 화질 '빠름'으로 다시 시도하세요." : e.message || String(e) });
  }
};

import { ref, shallowRef } from 'vue'

export type WorkerStatus = 'idle' | 'running' | 'done' | 'error'

/** Generic composable for Web Worker-based simulations */
export function useSimulation<TInput, TOutput>(workerFactory: () => Worker) {
  const status = ref<WorkerStatus>('idle')
  const result = shallowRef<TOutput | null>(null)
  const error = ref<string | null>(null)
  const progress = ref(0)

  let worker: Worker | null = null

  function run(input: TInput): Promise<TOutput> {
    if (worker) worker.terminate()
    worker = workerFactory()
    status.value = 'running'
    error.value = null
    result.value = null
    progress.value = 0

    return new Promise((resolve, reject) => {
      worker!.onmessage = (e) => {
        const msg = e.data as { type: string; payload: unknown }
        if (msg.type === 'progress') {
          progress.value = msg.payload as number
        } else if (msg.type === 'result') {
          result.value = msg.payload as TOutput
          status.value = 'done'
          resolve(msg.payload as TOutput)
        } else if (msg.type === 'error') {
          error.value = msg.payload as string
          status.value = 'error'
          reject(new Error(error.value))
        }
      }
      worker!.onerror = (e) => {
        error.value = e.message
        status.value = 'error'
        reject(e)
      }
      worker!.postMessage({ type: 'run', payload: input })
    })
  }

  function cancel() {
    if (worker) {
      worker.terminate()
      worker = null
    }
    status.value = 'idle'
  }

  return { status, result, error, progress, run, cancel }
}

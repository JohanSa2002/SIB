type Callback = (entry: IntersectionObserverEntry) => void

interface ObserverPool {
    observer: IntersectionObserver
    callbacks: Map<Element, Callback>
}

// One native IntersectionObserver per distinct threshold, reused across every
// caller — grids with many cards (e.g. DelayedVideoMedia in Discover/Home)
// would otherwise instantiate one observer per card.
const pools = new Map<number, ObserverPool>()

function getPool(threshold: number): ObserverPool {
    let pool = pools.get(threshold)
    if (!pool) {
        const callbacks = new Map<Element, Callback>()
        const observer = new IntersectionObserver((entries) => {
            for (const entry of entries) {
                callbacks.get(entry.target)?.(entry)
            }
        }, { threshold })
        pool = { observer, callbacks }
        pools.set(threshold, pool)
    }
    return pool
}

export function observeShared(el: Element, callback: Callback, threshold = 0.1): void {
    const pool = getPool(threshold)
    pool.callbacks.set(el, callback)
    pool.observer.observe(el)
}

export function unobserveShared(el: Element, threshold = 0.1): void {
    const pool = pools.get(threshold)
    if (!pool) return
    pool.observer.unobserve(el)
    pool.callbacks.delete(el)
}

//Turn 4 slider values from 0-100 into 4 weights that sum to 1.000

export function toWeights(sliders: number[]): number[] {
    const total = sliders[0] + sliders[1] + sliders[2] + sliders[3]
    if (total === 0) return [0.25, 0.25, 0.25, 0.25]

    
    const parts = [0, 0, 0, 0]//each weight in thousandthsrounded down
    let used = 0
    let biggest = 0
    for (let i = 0; i < 4; i++) {
        parts[i] = Math.floor(sliders[i] * 1000 / total)
        used = used + parts[i]
        if (sliders[i] > sliders[biggest]) biggest = i
    }

    parts[biggest] = parts[biggest] + (1000 - used)

    return [parts[0] / 1000, parts[1] / 1000, parts[2] / 1000, parts[3] / 1000]
}


export type Method = 'wlc' | 'fuzzy_and'

export type LotProps = {
    lot_id: string //BBL
    lot_name: string//address
    score: number
    rank: number
}

export type LotFeature = {
    type: 'Feature'
    geometry: { type: 'MultiPolygon'; coordinates: number[][][][] }
    properties: LotProps
}

export type LotCollection = {
    type: 'FeatureCollection'
    features: LotFeature[]
}

//Stakeholder scenarios same weights as sdss.stakeholder_profiles via step 10
//        order = [env, mob, soc, cost] as slider values 0-100
export const presets = [
    { id: 'balanced',       name: 'Balanced',       sliders: [25, 25, 25, 25] },
    { id: 'runoff_first',   name: 'Runoff first',   sliders: [55, 15, 15, 15] },
    { id: 'industry_first', name: 'Industry first', sliders: [15, 50, 10, 25] },
    { id: 'equity_first',   name: 'Equity first',   sliders: [25, 10, 50, 15] },
]

export const criteria = [
    'Environmental',
    'Mobility (freight)',
    'Social equity (DAC)',
    'Economic cost',
]

//Fixed breaks so WLC and Fuzzy AND maps compare directly via lab 12
export const scoreBreaks = [
    { min: 0.70, color: '#084081', label: '0.70 - 1.00 (highest)' },
    { min: 0.55, color: '#2b8cbe', label: '0.55 - 0.69' },
    { min: 0.40, color: '#7bccc4', label: '0.40 - 0.54' },
    { min: 0.25, color: '#ccebc5', label: '0.25 - 0.39' },
    { min: 0.00, color: '#f7fcf0', label: '0.00 - 0.24' },
]

export function scoreColor(score: number) {
    for (const b of scoreBreaks) {
        if (score >= b.min) return b.color
    }
    return '#f7fcf0'
}

export type BasemapKey = 'graybeard' | 'traditional'

//Middle of the study area extent from QGIS via step 3
export const defaultCenter: [number, number] = [-73.9415, 40.7199]   
export const defaultZoom = 14

import { createSlice, type PayloadAction, createAsyncThunk } from '@reduxjs/toolkit'
import type { RootState } from '../../app/store'
import type { LotCollection, Method } from '../../types/models'
import { presets } from '../../types/models'


export const fetchScores = createAsyncThunk(
    'scores/fetchScores',
    async ({ weights, method }: { weights: number[]; method: Method }) => {
        const start = performance.now()

        const url = '/api/score'
            + '?w_env=' + weights[0]
            + '&w_mob=' + weights[1]
            + '&w_soc=' + weights[2]
            + '&w_cost=' + weights[3]
            + '&method=' + method

        const response = await fetch(url)
        const json = await response.json()
        if (!response.ok) throw new Error(json.error)

        return { data: json as LotCollection, ms: performance.now() - start }
    },
)

interface ScoreState {
    sliders: number[] //slider 0-100 [env, mob, soc, cost]
    method: Method
    presetId: string | null //null = custom weights
    data: LotCollection | null
    ms: number | null           
    status: 'idle' | 'loading' | 'succeeded' | 'failed'
    error: string | null
}

const initialState: ScoreState = {
    sliders: [25, 25, 25, 25],
    method: 'wlc',
    presetId: 'balanced',
    data: null,
    ms: null,
    status: 'idle',
    error: null,
}

const scoreSlice = createSlice({
    name: 'scores',
    initialState,
    reducers: {
        setSlider(state, action: PayloadAction<{ index: number; value: number }>) {
            state.sliders[action.payload.index] = action.payload.value
            state.presetId = null
        },
        applyPreset(state, action: PayloadAction<string>) {
            for (const p of presets) {
                if (p.id === action.payload) {
                    state.sliders = [...p.sliders]
                    state.presetId = p.id
                    state.method = 'wlc'
                }
            }
        },
        setMethod(state, action: PayloadAction<Method>) {
            state.method = action.payload
        },
    },
    extraReducers: (builder) => {
        builder
            .addCase(fetchScores.pending, (state) => {
                state.status = 'loading'
            })
            .addCase(fetchScores.fulfilled, (state, action) => {
                state.status = 'succeeded'
                state.error = null
                state.data = action.payload.data
                state.ms = action.payload.ms
            })
            .addCase(fetchScores.rejected, (state, action) => {
                state.status = 'failed'
                state.error = action.error.message || null
            })
    },
})

export const { setSlider, applyPreset, setMethod } = scoreSlice.actions
export const selectScores = (state: RootState) => state.scores

export default scoreSlice.reducer

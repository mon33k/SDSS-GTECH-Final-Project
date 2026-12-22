import { createSlice, type PayloadAction } from '@reduxjs/toolkit'
import type { RootState } from '../../app/store'
import type { LotProps } from '../../types/models'


interface UIState {
    selectedLot: LotProps | null
}
const initialState: UIState = {
    selectedLot: null,
}

const uiSlice = createSlice({
    name: 'ui',
    initialState,
    reducers: {
        setSelectedLot(state, action: PayloadAction<LotProps>) {
            state.selectedLot = action.payload
        },
        clearSelectedLot(state) {
            state.selectedLot = null
        },
    },
})


export const { setSelectedLot, clearSelectedLot } = uiSlice.actions
export const selectSelectedLot = (state: RootState) => state.ui.selectedLot

export default uiSlice.reducer

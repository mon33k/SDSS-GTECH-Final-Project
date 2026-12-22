import { createSlice, type PayloadAction } from '@reduxjs/toolkit'
import type { RootState } from '../../app/store'
import { defaultCenter, defaultZoom, type BasemapKey } from '../../types/models'


type MapPosition = [number, number]

type FlyToOptions = {
    center: MapPosition
    zoom: number
}

interface MapState {
    center: MapPosition
    zoom: number
    basemap: BasemapKey
}

const initialState: MapState = {
    center: defaultCenter,
    zoom: defaultZoom,
    basemap: 'graybeard',
}

const mapSlice = createSlice({
    name: 'map',
    initialState,
    reducers: {
        flyTo(state, action: PayloadAction<FlyToOptions>) {
            state.center = action.payload.center
            state.zoom = action.payload.zoom
        },

        setBasemap(state, action: PayloadAction<BasemapKey>) {
            state.basemap = action.payload
        },
    },
})

export const { flyTo, setBasemap } = mapSlice.actions

export const selectMap = (state: RootState) => state.map

export default mapSlice.reducer

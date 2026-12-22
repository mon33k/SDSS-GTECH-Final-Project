import { configureStore } from '@reduxjs/toolkit'
import scoresReducer from '../features/scores/scoreSlice'
import mapReducer from '../features/map/mapSlice'
import uiReducer from '../features/ui/uiSlice'

export const store = configureStore({
    reducer: {
        scores: scoresReducer,
        map: mapReducer,
        ui: uiReducer,
    },
    middleware: (getDefaultMiddleware) =>
        getDefaultMiddleware({ serializableCheck: false }),
    devTools: true,
})

export type RootState = ReturnType<typeof store.getState>
export type AppDispatch = typeof store.dispatch

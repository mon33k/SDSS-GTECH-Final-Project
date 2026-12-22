import { useEffect } from 'react'
import { useAppDispatch, useAppSelector } from './hooks'
import { fetchScores, selectScores } from '../features/scores/scoreSlice'
import { toWeights } from '../features/scores/weights'
import Header from '../features/ui/Header'
import MapContainer from '../features/map/MapContainer'

const App = () => {
    const dispatch = useAppDispatch()
    const { sliders, method } = useAppSelector(selectScores)

    useEffect(() => {
        const timer = setTimeout(() => {
            dispatch(fetchScores({ weights: toWeights(sliders), method }))
        }, 300)

        return () => clearTimeout(timer)
    }, [dispatch, sliders, method])

    return (
        <div className="flex h-full flex-col">
            <Header />
            <main className="min-h-0 flex-1">
                <MapContainer />
            </main>
        </div>
    )
}

export default App

import { useAppDispatch, useAppSelector } from '../../app/hooks'
import { selectScores } from '../scores/scoreSlice'
import { setSelectedLot } from './uiSlice'
import { flyTo } from '../map/mapSlice'
import { lotCenter } from '../map/lotLayers'
import type { LotFeature } from '../../types/models'


const TopLotsBar = () => {
    const dispatch = useAppDispatch()
    const { data, ms, status, error } = useAppSelector(selectScores)

    if (!data) return null
    
    const top5 = data.features.slice(0, 5)//lots sorted by rank - first 5 are the top 5

    function goToLot(lot: LotFeature) {
        dispatch(setSelectedLot(lot.properties))
        dispatch(flyTo({ center: lotCenter(lot), zoom: 18 }))
    }

    let message = data.features.length + ' lots, ' + Math.round(ms ?? 0) + ' ms'
    if (status === 'loading') message = 'Scoring...'
    if (status === 'failed') message = 'Error: ' + error

    return (
        <div className="absolute bottom-6 left-1/2 z-30 flex w-max max-w-[90%] -translate-x-1/2 flex-wrap items-center gap-2 rounded-lg bg-white px-3 py-2 shadow-lg">
            <span className="text-xs text-gray-500">{message}</span>
            <span className="text-xs text-gray-500">Top 5:</span>

            {top5.map((lot) => (
                <button
                    key={lot.properties.lot_id}
                    type="button"
                    onClick={() => goToLot(lot)}
                    className="rounded-full border border-gray-300 px-3 py-1 text-sm hover:bg-gray-100"
                >
                    <b className="text-blue-600">#{lot.properties.rank}</b> {lot.properties.lot_name} ({lot.properties.score.toFixed(3)})
                </button>
            ))}
        </div>
    )
}

export default TopLotsBar   

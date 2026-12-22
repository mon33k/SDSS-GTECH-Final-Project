import { useAppDispatch, useAppSelector } from '../../app/hooks'
import { scoreColor } from '../../types/models'
import { clearSelectedLot, selectSelectedLot } from './uiSlice'
import { selectScores } from '../scores/scoreSlice'

const LotInfoPanel = () => {
    const dispatch = useAppDispatch()
    const selected = useAppSelector(selectSelectedLot)
    const { data, method } = useAppSelector(selectScores)

    if (!selected) return null

    let lot = selected
    if (data) {
        for (const f of data.features) {
            if (f.properties.lot_id === selected.lot_id) lot = f.properties
        }
    }

    function closePanel() {
        dispatch(clearSelectedLot())
    }

    return (
        <div className="absolute bottom-28 right-4 z-20 w-72 bg-white shadow-xl">
            <header className="flex items-center justify-between border-b p-3">
                <div className="flex items-center gap-2">
                    <span className="h-3 w-3 rounded-full" style={{ backgroundColor: scoreColor(lot.score) }} />
                    <div>
                        <h2 className="font-bold">{lot.lot_name}</h2>
                        <p className="text-xs text-gray-500">BBL {lot.lot_id}</p>
                    </div>
                </div>
                <button type="button" onClick={closePanel} className="text-gray-500 hover:text-gray-700">
                    ✕
                </button>
            </header>

            <div className="p-3 text-sm">
                <p>Score: <strong>{Number(lot.score).toFixed(4)}</strong></p>
                <p>Rank: <strong>#{lot.rank}</strong> of {data ? data.features.length : 0} lots</p>
                <p>Method: {method === 'wlc' ? 'WLC' : 'Fuzzy AND'}</p>
            </div>
        </div>
    )
}

export default LotInfoPanel

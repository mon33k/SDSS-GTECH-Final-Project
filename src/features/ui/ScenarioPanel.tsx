import { useState } from 'react'
import { useAppDispatch, useAppSelector } from '../../app/hooks'
import { criteria, presets } from '../../types/models'
import { applyPreset, selectScores, setMethod, setSlider } from '../scores/scoreSlice'
import { toWeights } from '../scores/weights'


const ScenarioPanel = () => {//Left panel stakeholder buttons method 4 weight sliders
    const [open, setOpen] = useState(true)
    const dispatch = useAppDispatch()
    const { sliders, method, presetId } = useAppSelector(selectScores)

    const weights = toWeights(sliders)
    const isFuzzy = method === 'fuzzy_and'

    return (
        <section className={`absolute left-4 top-4 z-30 max-h-[70vh] overflow-y-auto rounded bg-white px-2 py-2 shadow ${open ? 'w-72' : 'w-auto'}`}>
            <button type="button" onClick={() => setOpen(!open)} aria-expanded={open} className="flex items-center gap-2 px-2 text-xs sm:px-3 sm:text-sm">
                {open ? 'Scenario ▾' : 'Scenario ▸'}
            </button>

            {open && (
                <div className="mt-3">
                    <fieldset>
                        <legend className="w-full border-b border-gray-300 p-1 text-xs font-medium text-gray-500">
                            Stakeholder
                        </legend>
                        <div className="mt-2 flex flex-wrap gap-1">
                            {presets.map((p) => (
                                <button
                                    key={p.id}
                                    type="button"
                                    onClick={() => dispatch(applyPreset(p.id))}
                                    className={presetId === p.id
                                        ? 'rounded-full border border-blue-600 bg-blue-50 px-3 py-1 text-sm font-semibold text-blue-600'
                                        : 'rounded-full border border-gray-300 px-3 py-1 text-sm hover:bg-gray-100'}
                                >
                                    {p.name}
                                </button>
                            ))}
                        </div>
                    </fieldset>

                    <fieldset className="mt-3">
                        <legend className="w-full border-b border-gray-300 p-1 text-xs font-medium text-gray-500">
                            Combination method
                        </legend>
                        <div className="mt-2 flex flex-col gap-2">
                            <label className="flex cursor-pointer items-center gap-2 text-sm">
                                <input type="radio" name="method" className="h-4 w-4" checked={!isFuzzy} onChange={() => dispatch(setMethod('wlc'))} />
                                WLC (trade-offs allowed)
                            </label>
                            <label className="flex cursor-pointer items-center gap-2 text-sm">
                                <input type="radio" name="method" className="h-4 w-4" checked={isFuzzy} onChange={() => dispatch(setMethod('fuzzy_and'))} />
                                Fuzzy AND (lowest score)
                            </label>
                        </div>
                    </fieldset>

                    <fieldset className="mt-3">
                        <legend className="w-full border-b border-gray-300 p-1 text-xs font-medium text-gray-500">
                            Criteria weights
                        </legend>
                        <div className="mt-2 flex flex-col gap-2">
                            {criteria.map((name, i) => (
                                <label key={name} className="text-sm">
                                    <span className="flex justify-between">
                                        <span>{name}</span>
                                        <strong>{weights[i].toFixed(3)}</strong>
                                    </span>
                                    <input
                                        type="range"
                                        min={0}
                                        max={100}
                                        value={sliders[i]}
                                        disabled={isFuzzy}
                                        onChange={(e) => dispatch(setSlider({ index: i, value: Number(e.target.value) }))}
                                        className="w-full accent-blue-600"
                                    />
                                </label>
                            ))}
                            <p className="text-xs text-gray-500">
                                {isFuzzy ? 'Fuzzy AND uses the lowest of the 4 scores, so weights are not used.' : 'Weights always add up to 1.000'}
                            </p>
                        </div>
                    </fieldset>
                </div>
            )}
        </section>
    )
}

export default ScenarioPanel

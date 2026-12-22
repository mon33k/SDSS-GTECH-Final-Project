import { useState } from 'react'
import { useAppDispatch, useAppSelector } from '../../app/hooks'
import { scoreBreaks } from '../../types/models'
import { selectMap, setBasemap } from '../map/mapSlice'

const LegendPanel = () => {
    const [open, setOpen] = useState(true)
    const dispatch = useAppDispatch()
    const { basemap } = useAppSelector(selectMap)

    return (
        <section className={`absolute right-4 top-4 z-30 max-h-[50vh] overflow-y-auto rounded bg-white px-2 py-2 shadow ${open ? 'w-52' : 'w-auto'}`}>
            <button type="button" onClick={() => setOpen(!open)} aria-expanded={open} className="flex items-center gap-2 px-2 text-xs sm:px-3 sm:text-sm">
                {open ? 'Legend ▾' : 'Legend ▸'}
            </button>

            {open && (
                <div className="mt-3">
                    <fieldset>
                        <legend className="w-full border-b border-gray-300 p-1 text-xs font-medium text-gray-500">
                            Priority score
                        </legend>
                        <div className="mt-2 flex flex-col gap-2">
                            {scoreBreaks.map((b) => (
                                <div key={b.min} className="flex items-center gap-2 text-sm">
                                    <span className="h-3 w-3 rounded-full border border-gray-300" style={{ backgroundColor: b.color }} />
                                    {b.label}
                                </div>
                            ))}
                        </div>
                    </fieldset>

                    <fieldset className="mt-3">
                        <legend className="w-full border-b border-gray-300 p-1 text-xs font-medium text-gray-500">
                            Basemap
                        </legend>
                        <div className="mt-2 flex flex-col gap-2">
                            <label className="flex cursor-pointer items-center gap-2 text-sm">
                                <input type="radio" name="basemap" className="h-4 w-4" checked={basemap === 'graybeard'} onChange={() => dispatch(setBasemap('graybeard'))} />
                                Graybeard (Map v2)
                            </label>
                            <label className="flex cursor-pointer items-center gap-2 text-sm">
                                <input type="radio" name="basemap" className="h-4 w-4" checked={basemap === 'traditional'} onChange={() => dispatch(setBasemap('traditional'))} />
                                Traditional OSM
                            </label>
                        </div>
                    </fieldset>
                </div>
            )}
        </section>
    )
}

export default LegendPanel

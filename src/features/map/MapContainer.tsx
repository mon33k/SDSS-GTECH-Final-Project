import { useEffect, useRef, useState } from 'react'
import type { Map as MapLibreMap } from 'maplibre-gl'
import 'maplibre-gl/dist/maplibre-gl.css'

import { createMap } from './createMap'
import MapArea from './MapArea'
import SplashScreen from '../ui/SplashScreen'
import ScenarioPanel from '../ui/ScenarioPanel'
import LegendPanel from '../ui/LegendPanel'
import LotInfoPanel from '../ui/LotInfoPanel'
import TopLotsBar from '../ui/TopLotsBar'

const MapContainer = () => {
    const [map, setMap] = useState<MapLibreMap | null>(null)
    const containerRef = useRef<HTMLDivElement | null>(null)

    useEffect(() => {
        if (!containerRef.current) return

        const mapInstance = createMap(containerRef.current)

        mapInstance.once('load', () => setMap(mapInstance))

        const resizeObserver = new ResizeObserver(() => {
            mapInstance.resize()
        })

        resizeObserver.observe(containerRef.current)

        return () => {
            mapInstance.remove()
            resizeObserver.disconnect()
        }
    }, [])

    return (
        <div className="map-container relative h-full w-full">
            <SplashScreen mapReady={map !== null} />
            <div ref={containerRef} className="h-full w-full" />

            {map && <MapArea map={map} />}

            <ScenarioPanel />
            <LegendPanel />
            <LotInfoPanel />
            <TopLotsBar />
        </div>
    )
}

export default MapContainer

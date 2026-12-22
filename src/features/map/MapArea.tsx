import { useEffect } from 'react'
import type { Map as MapLibreMap, GeoJSONSource, MapLayerMouseEvent } from 'maplibre-gl'
import { useAppDispatch, useAppSelector } from '../../app/hooks'
import { selectScores } from '../scores/scoreSlice'
import { selectMap } from './mapSlice'
import { selectSelectedLot, setSelectedLot } from '../ui/uiSlice'
import { addLotLayers } from './lotLayers'
import type { LotProps } from '../../types/models'

type MapAreaProps = {
    map: MapLibreMap
}

const MapArea = ({ map }: MapAreaProps) => {
    const dispatch = useAppDispatch()
    const { data } = useAppSelector(selectScores)
    const mapState = useAppSelector(selectMap)
    const selectedLot = useAppSelector(selectSelectedLot)

    useEffect(() => {
        addLotLayers(map)

        function onLotClick(e: MapLayerMouseEvent) {
            const lot = e.features?.[0]?.properties as LotProps | undefined
            if (lot) dispatch(setSelectedLot(lot))
        }

        function showPointer() {
            map.getCanvas().style.cursor = 'pointer'
        }

        function hidePointer() {
            map.getCanvas().style.cursor = ''
        }

        map.on('click', 'lots-fill', onLotClick)
        map.on('mouseenter', 'lots-fill', showPointer)
        map.on('mouseleave', 'lots-fill', hidePointer)

        return () => {
            map.off('click', 'lots-fill', onLotClick)
            map.off('mouseenter', 'lots-fill', showPointer)
            map.off('mouseleave', 'lots-fill', hidePointer)
        }
    }, [map, dispatch])

    useEffect(() => {
        if (!data) return
        const source = map.getSource('lots') as GeoJSONSource
        source.setData(data)
    }, [map, data])

    useEffect(() => {
        const id = selectedLot ? selectedLot.lot_id : ''
        map.setFilter('lots-selected', ['==', ['get', 'lot_id'], id])
    }, [map, selectedLot])

    useEffect(() => {
        map.flyTo({
            center: mapState.center,
            zoom: mapState.zoom,
            duration: 800,
        })
    }, [map, mapState.center, mapState.zoom])

    useEffect(() => {
        if (mapState.basemap === 'traditional') {
            map.setLayoutProperty('osm-basemap', 'visibility', 'visible')
        } else {
            map.setLayoutProperty('osm-basemap', 'visibility', 'none')
        }
    }, [map, mapState.basemap])

    return null
}

export default MapArea

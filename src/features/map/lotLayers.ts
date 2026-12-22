import type { Map as MapLibreMap } from 'maplibre-gl'
import type { LotFeature } from '../../types/models'

export function addLotLayers(map: MapLibreMap) {
    if (map.getSource('lots')) return

    map.addSource('osm', {
        type: 'raster',
        tiles: ['https://tile.openstreetmap.org/{z}/{x}/{y}.png'],
        tileSize: 256,
        attribution: '&copy; OpenStreetMap contributors',
    })
    map.addLayer({
        id: 'osm-basemap',
        type: 'raster',
        source: 'osm',
        layout: { visibility: 'none' },
    })
    map.addSource('lots', {
        type: 'geojson',
        data: { type: 'FeatureCollection', features: [] },
    })
    map.addLayer({
        id: 'lots-fill',
        type: 'fill',
        source: 'lots',
        paint: {
            'fill-color': [
                'step', ['get', 'score'],
                '#f7fcf0',
                0.25, '#ccebc5',
                0.40, '#7bccc4',
                0.55, '#2b8cbe',
                0.70, '#084081',
            ],
            'fill-opacity': 0.75,
        },
    })
    map.addLayer({
        id: 'lots-line',
        type: 'line',
        source: 'lots',
        paint: { 'line-color': '#64748b', 'line-width': 0.3 },
    })
    map.addLayer({
        id: 'lots-selected',
        type: 'line',
        source: 'lots',
        filter: ['==', ['get', 'lot_id'], ''],
        paint: { 'line-color': '#007aff', 'line-width': 3 },
    })
}

export function lotCenter(lot: LotFeature): [number, number] {
    const outline = lot.geometry.coordinates[0][0] //first polygon
    let sumLon = 0
    let sumLat = 0
    for (const point of outline) {
        sumLon = sumLon + point[0]
        sumLat = sumLat + point[1]
    }
    return [sumLon / outline.length, sumLat / outline.length]
}

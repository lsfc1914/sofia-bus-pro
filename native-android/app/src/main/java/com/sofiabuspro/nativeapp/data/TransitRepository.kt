package com.sofiabuspro.nativeapp.data

import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.flow
import javax.inject.Inject
import kotlin.math.PI
import kotlin.math.sin

interface TransitRepository {
    fun observeVehicles(): Flow<List<TransitVehicle>>
}

class MockTransitRepository @Inject constructor() : TransitRepository {
    private val initialVehicles = listOf(
        TransitVehicle(
            id = "Sofia-4821",
            lineNumber = "76",
            type = TransitType.BUS,
            routeName = "Гоце Делчев – ж.к. Младост",
            destination = "ж.к. Младост 4",
            latitude = 42.6881,
            longitude = 23.3211,
            heading = 38f,
            delayMinutes = 0,
            currentStop = 8,
            totalStops = 30
        ),
        TransitVehicle(
            id = "Sofia-7314",
            lineNumber = "5",
            type = TransitType.TRAM,
            routeName = "Съдебна палата – Княжево",
            destination = "Княжево",
            latitude = 42.6947,
            longitude = 23.3158,
            heading = 190f,
            delayMinutes = 4,
            currentStop = 12,
            totalStops = 24
        ),
        TransitVehicle(
            id = "Sofia-2093",
            lineNumber = "9",
            type = TransitType.TRAM,
            routeName = "Ж.к. Борово – пл. Журналист",
            destination = "пл. Журналист",
            latitude = 42.6977,
            longitude = 23.3294,
            heading = 75f,
            delayMinutes = 0,
            currentStop = 5,
            totalStops = 21
        ),
        TransitVehicle(
            id = "Sofia-1150",
            lineNumber = "2",
            type = TransitType.TROLLEY,
            routeName = "Ж.к. Бъкстон – Студентски град",
            destination = "Студентски град",
            latitude = 42.7011,
            longitude = 23.3174,
            heading = 275f,
            delayMinutes = 2,
            currentStop = 3,
            totalStops = 28
        ),
        TransitVehicle(
            id = "Sofia-M1-04",
            lineNumber = "M1",
            type = TransitType.METRO,
            routeName = "М1 · Сливница – Бизнес парк",
            destination = "Бизнес парк",
            latitude = 42.6951,
            longitude = 23.3341,
            heading = 110f,
            delayMinutes = 0,
            currentStop = 8,
            totalStops = 30
        ),
        TransitVehicle(
            id = "Sofia-2218",
            lineNumber = "72",
            type = TransitType.BUS,
            routeName = "Ж.к. Западен парк – хотел Плиска",
            destination = "хотел Плиска",
            latitude = 42.7052,
            longitude = 23.3239,
            heading = 15f,
            delayMinutes = 6,
            currentStop = 17,
            totalStops = 35
        )
    )

    override fun observeVehicles(): Flow<List<TransitVehicle>> = flow {
        var tick = 0
        while (true) {
            emit(
                initialVehicles.mapIndexed { index, vehicle ->
                    val step = sin((tick + index) * PI / 20) * 0.0004
                    vehicle.copy(
                        latitude = vehicle.latitude + step,
                        longitude = vehicle.longitude - step * 0.7,
                        heading = (vehicle.heading + tick * 3f) % 360f
                    )
                }
            )
            tick++
            delay(4_000)
        }
    }
}

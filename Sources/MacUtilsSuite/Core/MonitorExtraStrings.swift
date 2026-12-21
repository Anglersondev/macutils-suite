// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation

/// Text for the monitor additions: the CPU temperature reading choice and the
/// names in the list of every sensor.
struct MonitorExtraStrings {
    let average: String
    let hottest: String
    let cpuTemperature: String
    let peak: String
    let allSensors: String
    let cpuDieAverage: String
    let cpuDieMaximum: String
    let gpuDieMaximum: String
    let airflowLeft: String
    let airflowRight: String
    let battery: String
    let cpuPerformance: String
    let cpuEfficiency: String
    let cpuCore: String
    let memory: String
    let airflow: String
    let wireless: String
    let chassis: String
    let powerSupply: String
    let display: String

    static func localized(_ language: AppLanguage) -> MonitorExtraStrings {
        switch language {
        case .enUS: return enUS
        // Catalan, Czech and Dutch show the English text until it is translated.
        case .nl, .cs, .ca: return enUS
        case .ptBR: return ptBR
        case .tr: return tr
        case .ru: return ru
        case .es: return es
        case .sk: return sk
        case .de: return de
        case .fr: return fr
        case .it: return it
        case .ja: return ja
        case .ko: return ko
        case .uk: return uk
        case .zhHans: return zhHans
        case .zhTW: return zhTW
        case .zhHK: return zhHK
        }
    }

    static let enUS = MonitorExtraStrings(
        average: "Average",
        hottest: "Hottest",
        cpuTemperature: "CPU temperature",
        peak: "peak",
        allSensors: "All sensors",
        cpuDieAverage: "CPU die average",
        cpuDieMaximum: "CPU die maximum",
        gpuDieMaximum: "GPU die maximum",
        airflowLeft: "Airflow left",
        airflowRight: "Airflow right",
        battery: "Battery",
        cpuPerformance: "CPU performance",
        cpuEfficiency: "CPU efficiency",
        cpuCore: "CPU core",
        memory: "Memory",
        airflow: "Airflow",
        wireless: "Wireless",
        chassis: "Chassis",
        powerSupply: "Power supply",
        display: "Display"
    )

    static let ptBR = MonitorExtraStrings(
        average: "Média",
        hottest: "Mais quente",
        cpuTemperature: "Temperatura da CPU",
        peak: "pico",
        allSensors: "Todos os sensores",
        cpuDieAverage: "Média do chip (CPU)",
        cpuDieMaximum: "Máxima do chip (CPU)",
        gpuDieMaximum: "Máxima do chip (GPU)",
        airflowLeft: "Fluxo de ar esquerdo",
        airflowRight: "Fluxo de ar direito",
        battery: "Bateria",
        cpuPerformance: "CPU desempenho",
        cpuEfficiency: "CPU eficiência",
        cpuCore: "Núcleo da CPU",
        memory: "Memória",
        airflow: "Fluxo de ar",
        wireless: "Rede sem fio",
        chassis: "Carcaça",
        powerSupply: "Fonte de energia",
        display: "Tela"
    )

    static let tr = MonitorExtraStrings(
        average: "Ortalama",
        hottest: "En sıcak",
        cpuTemperature: "CPU sıcaklığı",
        peak: "tepe",
        allSensors: "Tüm sensörler",
        cpuDieAverage: "CPU yongası ortalaması",
        cpuDieMaximum: "CPU yongası en yüksek",
        gpuDieMaximum: "GPU yongası en yüksek",
        airflowLeft: "Hava akışı sol",
        airflowRight: "Hava akışı sağ",
        battery: "Pil",
        cpuPerformance: "CPU performans",
        cpuEfficiency: "CPU verimlilik",
        cpuCore: "CPU çekirdeği",
        memory: "Bellek",
        airflow: "Hava akışı",
        wireless: "Kablosuz",
        chassis: "Kasa",
        powerSupply: "Güç kaynağı",
        display: "Ekran"
    )

    static let ru = MonitorExtraStrings(
        average: "Средняя",
        hottest: "Самая горячая",
        cpuTemperature: "Температура ЦП",
        peak: "пик",
        allSensors: "Все датчики",
        cpuDieAverage: "Средняя по кристаллу ЦП",
        cpuDieMaximum: "Максимум кристалла ЦП",
        gpuDieMaximum: "Максимум кристалла ГП",
        airflowLeft: "Воздушный поток слева",
        airflowRight: "Воздушный поток справа",
        battery: "Аккумулятор",
        cpuPerformance: "ЦП производительность",
        cpuEfficiency: "ЦП эффективность",
        cpuCore: "Ядро ЦП",
        memory: "Память",
        airflow: "Воздушный поток",
        wireless: "Беспроводная связь",
        chassis: "Корпус",
        powerSupply: "Блок питания",
        display: "Дисплей"
    )

    static let es = MonitorExtraStrings(
        average: "Media",
        hottest: "Más caliente",
        cpuTemperature: "Temperatura de la CPU",
        peak: "pico",
        allSensors: "Todos los sensores",
        cpuDieAverage: "Media del chip (CPU)",
        cpuDieMaximum: "Máxima del chip (CPU)",
        gpuDieMaximum: "Máxima del chip (GPU)",
        airflowLeft: "Flujo de aire izquierdo",
        airflowRight: "Flujo de aire derecho",
        battery: "Batería",
        cpuPerformance: "CPU rendimiento",
        cpuEfficiency: "CPU eficiencia",
        cpuCore: "Núcleo de la CPU",
        memory: "Memoria",
        airflow: "Flujo de aire",
        wireless: "Inalámbrico",
        chassis: "Carcasa",
        powerSupply: "Fuente de alimentación",
        display: "Pantalla"
    )

    static let sk = MonitorExtraStrings(
        average: "Priemer",
        hottest: "Najteplejšie",
        cpuTemperature: "Teplota CPU",
        peak: "špička",
        allSensors: "Všetky senzory",
        cpuDieAverage: "Priemer čipu CPU",
        cpuDieMaximum: "Maximum čipu CPU",
        gpuDieMaximum: "Maximum čipu GPU",
        airflowLeft: "Prúdenie vzduchu vľavo",
        airflowRight: "Prúdenie vzduchu vpravo",
        battery: "Batéria",
        cpuPerformance: "CPU výkon",
        cpuEfficiency: "CPU účinnosť",
        cpuCore: "Jadro CPU",
        memory: "Pamäť",
        airflow: "Prúdenie vzduchu",
        wireless: "Bezdrôtové",
        chassis: "Šasi",
        powerSupply: "Napájací zdroj",
        display: "Displej"
    )

    static let de = MonitorExtraStrings(
        average: "Durchschnitt",
        hottest: "Heißester",
        cpuTemperature: "CPU-Temperatur",
        peak: "Spitze",
        allSensors: "Alle Sensoren",
        cpuDieAverage: "CPU-Chip Durchschnitt",
        cpuDieMaximum: "CPU-Chip Maximum",
        gpuDieMaximum: "GPU-Chip Maximum",
        airflowLeft: "Luftstrom links",
        airflowRight: "Luftstrom rechts",
        battery: "Batterie",
        cpuPerformance: "CPU Leistung",
        cpuEfficiency: "CPU Effizienz",
        cpuCore: "CPU-Kern",
        memory: "Speicher",
        airflow: "Luftstrom",
        wireless: "Drahtlos",
        chassis: "Gehäuse",
        powerSupply: "Netzteil",
        display: "Display"
    )

    static let fr = MonitorExtraStrings(
        average: "Moyenne",
        hottest: "La plus chaude",
        cpuTemperature: "Température du processeur",
        peak: "pic",
        allSensors: "Tous les capteurs",
        cpuDieAverage: "Moyenne de la puce (CPU)",
        cpuDieMaximum: "Maximum de la puce (CPU)",
        gpuDieMaximum: "Maximum de la puce (GPU)",
        airflowLeft: "Flux d’air gauche",
        airflowRight: "Flux d’air droit",
        battery: "Batterie",
        cpuPerformance: "CPU performance",
        cpuEfficiency: "CPU efficacité",
        cpuCore: "Cœur du processeur",
        memory: "Mémoire",
        airflow: "Flux d’air",
        wireless: "Sans fil",
        chassis: "Châssis",
        powerSupply: "Alimentation",
        display: "Écran"
    )

    static let it = MonitorExtraStrings(
        average: "Media",
        hottest: "Più caldo",
        cpuTemperature: "Temperatura della CPU",
        peak: "picco",
        allSensors: "Tutti i sensori",
        cpuDieAverage: "Media del chip (CPU)",
        cpuDieMaximum: "Massimo del chip (CPU)",
        gpuDieMaximum: "Massimo del chip (GPU)",
        airflowLeft: "Flusso d’aria sinistro",
        airflowRight: "Flusso d’aria destro",
        battery: "Batteria",
        cpuPerformance: "CPU prestazioni",
        cpuEfficiency: "CPU efficienza",
        cpuCore: "Core della CPU",
        memory: "Memoria",
        airflow: "Flusso d’aria",
        wireless: "Wireless",
        chassis: "Scocca",
        powerSupply: "Alimentatore",
        display: "Schermo"
    )

    static let ja = MonitorExtraStrings(
        average: "平均",
        hottest: "最高温",
        cpuTemperature: "CPU温度",
        peak: "ピーク",
        allSensors: "すべてのセンサー",
        cpuDieAverage: "CPUダイ平均",
        cpuDieMaximum: "CPUダイ最大",
        gpuDieMaximum: "GPUダイ最大",
        airflowLeft: "エアフロー左",
        airflowRight: "エアフロー右",
        battery: "バッテリー",
        cpuPerformance: "CPU高性能",
        cpuEfficiency: "CPU高効率",
        cpuCore: "CPUコア",
        memory: "メモリ",
        airflow: "エアフロー",
        wireless: "ワイヤレス",
        chassis: "筐体",
        powerSupply: "電源",
        display: "ディスプレイ"
    )

    static let ko = MonitorExtraStrings(
        average: "평균",
        hottest: "최고 온도",
        cpuTemperature: "CPU 온도",
        peak: "최고",
        allSensors: "모든 센서",
        cpuDieAverage: "CPU 다이 평균",
        cpuDieMaximum: "CPU 다이 최대",
        gpuDieMaximum: "GPU 다이 최대",
        airflowLeft: "공기 흐름 왼쪽",
        airflowRight: "공기 흐름 오른쪽",
        battery: "배터리",
        cpuPerformance: "CPU 성능",
        cpuEfficiency: "CPU 효율",
        cpuCore: "CPU 코어",
        memory: "메모리",
        airflow: "공기 흐름",
        wireless: "무선",
        chassis: "섀시",
        powerSupply: "전원 공급 장치",
        display: "디스플레이"
    )

    static let uk = MonitorExtraStrings(
        average: "Середня",
        hottest: "Найгарячіша",
        cpuTemperature: "Температура ЦП",
        peak: "пік",
        allSensors: "Усі датчики",
        cpuDieAverage: "Середня по кристалу ЦП",
        cpuDieMaximum: "Максимум кристала ЦП",
        gpuDieMaximum: "Максимум кристала ГП",
        airflowLeft: "Повітряний потік ліворуч",
        airflowRight: "Повітряний потік праворуч",
        battery: "Акумулятор",
        cpuPerformance: "ЦП продуктивність",
        cpuEfficiency: "ЦП ефективність",
        cpuCore: "Ядро ЦП",
        memory: "Пам’ять",
        airflow: "Повітряний потік",
        wireless: "Бездротовий зв’язок",
        chassis: "Корпус",
        powerSupply: "Блок живлення",
        display: "Дисплей"
    )

    static let zhHans = MonitorExtraStrings(
        average: "平均",
        hottest: "最热",
        cpuTemperature: "CPU 温度",
        peak: "峰值",
        allSensors: "所有传感器",
        cpuDieAverage: "CPU 芯片平均",
        cpuDieMaximum: "CPU 芯片最高",
        gpuDieMaximum: "GPU 芯片最高",
        airflowLeft: "左侧气流",
        airflowRight: "右侧气流",
        battery: "电池",
        cpuPerformance: "CPU 性能核心",
        cpuEfficiency: "CPU 能效核心",
        cpuCore: "CPU 核心",
        memory: "内存",
        airflow: "气流",
        wireless: "无线",
        chassis: "机身",
        powerSupply: "电源",
        display: "显示屏"
    )

    static let zhTW = MonitorExtraStrings(
        average: "平均",
        hottest: "最熱",
        cpuTemperature: "CPU 溫度",
        peak: "峰值",
        allSensors: "所有感測器",
        cpuDieAverage: "CPU 晶片平均",
        cpuDieMaximum: "CPU 晶片最高",
        gpuDieMaximum: "GPU 晶片最高",
        airflowLeft: "左側氣流",
        airflowRight: "右側氣流",
        battery: "電池",
        cpuPerformance: "CPU 效能核心",
        cpuEfficiency: "CPU 節能核心",
        cpuCore: "CPU 核心",
        memory: "記憶體",
        airflow: "氣流",
        wireless: "無線",
        chassis: "機身",
        powerSupply: "電源",
        display: "顯示器"
    )

    static let zhHK = MonitorExtraStrings(
        average: "平均",
        hottest: "最熱",
        cpuTemperature: "CPU 溫度",
        peak: "峰值",
        allSensors: "所有感應器",
        cpuDieAverage: "CPU 晶片平均",
        cpuDieMaximum: "CPU 晶片最高",
        gpuDieMaximum: "GPU 晶片最高",
        airflowLeft: "左側氣流",
        airflowRight: "右側氣流",
        battery: "電池",
        cpuPerformance: "CPU 效能核心",
        cpuEfficiency: "CPU 節能核心",
        cpuCore: "CPU 核心",
        memory: "記憶體",
        airflow: "氣流",
        wireless: "無線",
        chassis: "機身",
        powerSupply: "電源",
        display: "顯示器"
    )
}

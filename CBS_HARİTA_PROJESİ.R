# Gerekli Kütüphaneler
if(!require(shiny)) install.packages("shiny")
if(!require(threejs)) install.packages("threejs")
if(!require(plotly)) install.packages("plotly")
if(!require(shinydashboard)) install.packages("shinydashboard")

library(shiny)
library(threejs)
library(plotly)
library(shinydashboard)

# Uygulama Arayüzü (UI)
ui <- dashboardPage(
  skin = "blue",
  dashboardHeader(title = "YBS - GIS Dashboard"),
  
  dashboardSidebar(
    sidebarMenu(
      menuItem("3B Geoid Dunya", tabName = "globe", icon = icon("globe")),
      menuItem("Veri Analizleri", tabName = "charts", icon = icon("chart-bar")),
      helpText("Dunyanın uzerinde donmek için fareyi kullanın.")
    )
  ),
  
  dashboardBody(
    tabItems(
      # Birinci Sekme: 3B Geoid Harita
      tabItem(tabName = "globe",
              fluidRow(
                box(width = 12, title = "3B Interaktif Dunya (Geoid)", status = "primary", solidHeader = TRUE,
                    globeOutput("globePlot", height = "650px"))
              )
      ),
      
      # İkinci Sekme: Grafikler
      tabItem(tabName = "charts",
              fluidRow(
                box(width = 6, title = "Kuresel Arazi Kullanımı (Yuzde)", status = "info",
                    plotlyOutput("landCover")),
                box(width = 6, title = "Buzul Kaybı Trendi (1980-2025)", status = "warning",
                    plotlyOutput("glacierTrend"))
              )
      )
    )
  )
)

# Sunucu Mantığı (Server)
server <- function(input, output) {
  
  # 3B Dunya Render
  output$globePlot <- renderGlobe({
    globejs(
      img = "https://eoimages.gsfc.nasa.gov/images/imagerecords/73000/73909/world.topo.bathy.200412.3x5400x2700.jpg",
      atmosphere = TRUE,
      bg = "black"
    )
  })
  
  # Arazi Kullanımı Grafigi
  output$landCover <- renderPlotly({
    data <- data.frame(
      Kategori = c("Denizler", "Ormanlar", "Karalar", "Buzullar"),
      Yuzde = c(71, 15, 10, 4)
    )
    plot_ly(data, labels = ~Kategori, values = ~Yuzde, type = 'pie', hole = 0.4) %>%
      layout(showlegend = TRUE)
  })
  
  # Buzul Trendi Grafigi
  output$glacierTrend <- renderPlotly({
    yillar <- 1980:2025
    deger <- seq(100, 40, length.out = length(yillar)) + rnorm(length(yillar), 0, 2)
    plot_ly(x = ~yillar, y = ~deger, type = 'scatter', mode = 'lines+markers', name = 'Buzul Oranı') %>%
      layout(yaxis = list(title = "Kutle Endeksi"), xaxis = list(title = "Yıl"))
  })
}

# Uygulamayı Baslat
shinyApp(ui, server)
using FITSIO
using Makie, GLMakie
using Photometry
using ImageFiltering

data_folder = "../../CQTau/20250903_CQ_Tau"

data_all_files = readdir(data_folder)

flats_files_indices = findall(x -> x[1:4] == "flat", data_all_files)
flats_files = data_all_files[flats_files_indices]
darks_files_indices = findall(x -> x[8] == 'D', data_all_files)
darks_files = data_all_files[darks_files_indices]

flats_files_bands = unique(map(x -> x[6], flats_files))

band = flats_files_bands[1]

flats_band_files_indices = findall(x -> x[6] == band, flats_files)
flats_band_files = flats_files[flats_band_files_indices]

band_files_indices = findall(x -> x[8] == band, data_all_files)
band_files = data_all_files[band_files_indices]

for file in band_files
    fits = FITS("$data_folder/$file")
    header = read_header(fits[1])
    println(header["DATE-OBS"])
end

fits = FITS("$data_folder/$(darks_files[1])")
header = read_header(fits[1])
width, height = header["NAXIS1"], header["NAXIS2"]

mean_dark = zeros(width, height)
for file in darks_files
    fits = FITS("$data_folder/$file")
    data = read(fits[1])
    header = read_header(fits[1])
    exp_time = header["EXPTIME"]
    println("dark: $exp_time")
    mean_dark += data/length(darks_files)/exp_time
end

fits = FITS("$data_folder/$(flats_files[1])")
header = read_header(fits[1])
width, height = header["NAXIS1"], header["NAXIS2"]
mean_flat = zeros(width, height)
for file in flats_files
    fits = FITS("$data_folder/$file")
    data = read(fits[1])
    header = read_header(fits[1])
    exp_time = header["EXPTIME"]
    println("flat: $exp_time")
    mean_flat += (data)/length(flats_files)
end
data = read(fits[1])

fig = Figure()
ax = Axis(fig[1,1][1,1], aspect = DataAspect())


hm = heatmap!(ax, log10.(read(FITS("$data_folder/$(band_files[1])")[1])))
colorbar = Colorbar(fig[1,1][1,2], hm)

fig
# Supply a local RData file containing mysample. Run from the project root.
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1L) stop("Usage: Rscript analysis.R /path/to/mysample.RData")
input <- new.env(parent = emptyenv())
load(args[1], envir = input)
dogs <- input$mysample
stopifnot(is.data.frame(dogs), all(c("Breed", "Rehomed", "Age", "Health") %in% names(dogs)))

unknown_time <- is.na(dogs$Rehomed) | dogs$Rehomed == 99999
known_time <- dogs[!unknown_time, ]
known_breed <- known_time[!is.na(known_time$Breed), ]
clean <- known_breed[known_breed$Rehomed >= 0, ]
flow <- c(initial = nrow(dogs), unknown_time = sum(unknown_time),
          unknown_breed = nrow(known_time) - nrow(known_breed),
          negative_time = nrow(known_breed) - nrow(clean), retained = nrow(clean))
print(flow)

breeds <- c("Border Collie", "Greyhound", "Mixed Breed")
stopifnot(setequal(as.character(clean$Breed), breeds))
groups <- split(clean, factor(clean$Breed, levels = breeds))
summary <- do.call(rbind, lapply(groups, function(group) {
  weeks <- group$Rehomed
  interval <- t.test(weeks, mu = 27)$conf.int
  quartiles <- quantile(weeks, c(.25, .75), names = FALSE)
  counts <- hist(weeks, breaks = c(0, 10, 20, 30, 40, Inf),
                 right = FALSE, plot = FALSE)$counts
  c(n = length(weeks), mean = mean(weeks), lower = interval[1],
    upper = interval[2], median = median(weeks), q1 = quartiles[1],
    q3 = quartiles[2], sd = sd(weeks), health = mean(group$Health, na.rm = TRUE),
    puppy = mean(group$Age == "Puppy", na.rm = TRUE), bin0 = counts[1],
    bin10 = counts[2], bin20 = counts[3], bin30 = counts[4], bin40 = counts[5])
}))
pairs <- combn(breeds, 2, simplify = FALSE)
differences <- do.call(rbind, lapply(pairs, function(pair) {
  first <- groups[[pair[1]]]$Rehomed
  second <- groups[[pair[2]]]$Rehomed
  result <- t.test(first, second, var.equal = FALSE)
  data.frame(first = pair[1], second = pair[2], estimate = mean(first) - mean(second),
             lower = result$conf.int[1], upper = result$conf.int[2])
}))
stopifnot(sum(summary[, "n"]) == flow["retained"],
          all(rowSums(summary[, 11:15]) == summary[, "n"]))
write.csv(summary, "docs/breeds.csv")
write.csv(differences, "docs/comparisons.csv", row.names = FALSE)
write.csv(as.data.frame(t(flow)), "docs/cleaning.csv", row.names = FALSE)
print(round(summary[, 1:10], 2))
print(differences)

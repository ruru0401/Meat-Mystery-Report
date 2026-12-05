# Read sequences
dna_aligned <- ape::read.dna(
  "all_outlets_aligned.fasta",
  format = "fasta",
  as.matrix = FALSE
)

# Calculate p-distances 
dna_dist <- ape::dist.dna(
  dna_aligned,
  model = "JC69",
)

# Perform PCoA
pcoa_result <- cmdscale(dna_dist, k = 10, eig = TRUE)

pcoa_df <- as.data.frame(pcoa_result$points)
colnames(pcoa_df) <- paste0("PCoA", seq_len(ncol(pcoa_df)))

# Extract the outlet, ex. outlet_01|seq013
pcoa_df$Outlet <- sub("\\|.*$", "", rownames(pcoa_df))

# Calculate percentages from positive eigenvalues
eig <- pcoa_result$eig
axis_pct <- 100 * eig[1:2] / sum(eig[eig > 0])

library(ggplot2)

ggplot(pcoa_df, aes(x = PCoA1, y = PCoA2, colour = Outlet)) +
  geom_point(size = 3, alpha = 0.8) +
  labs(
    x = paste0("PCoA1 (", round(variance[1], 1), "%)"),
    y = paste0("PCoA2 (", round(variance[2], 1), "%)"),
    title = "PCoA: Axes 1 and 2",
    colour = "Food outlet") +
  theme_classic()

#############################################################
# Clustering
pcoa_coords <- pcoa_df[, paste0("PCoA", 1:10)]
pcoa_dist <- dist(pcoa_coords)

k_values <- 2:10
mean_silhouette <- numeric(length(k_values))

# Calculate silhouette score
set.seed(123)

for (i in seq_along(k_values)) {
  km_test <- kmeans(
    pcoa_coords,
    centers = k_values[i],
    nstart = 25
  )
  
  sil <- cluster::silhouette(km_test$cluster, pcoa_dist)
  mean_silhouette[i] <- mean(sil[, "sil_width"])
}

# Choose k 
optimal_k <- k_values[which.max(mean_silhouette)]
set.seed(123)

km_optimal <- kmeans(
  pcoa_coords,
  centers = optimal_k,
  nstart = 25
)

pcoa_df$Cluster <- factor(km_optimal$cluster)

ggplot(pcoa_df, aes(x = PCoA1, y = PCoA2, colour = Cluster)) +
  geom_point(size = 3, alpha = 0.9) +
  labs(
    x = paste0("PCoA1 (", round(variance[1], 1), "%)"),
    y = paste0("PCoA2 (", round(variance[2], 1), "%)"),
    title = "PCoA of bacterial DNA sequences",
    colour = "Sequence group"
  ) +
  theme_classic()

#######################################################################
# step3_Select representative sequences
# Select sequence with the lowest mean pairwise DNA distance
distance_matrix <- as.matrix(dna_dist)
ids_by_group <- split(rownames(pcoa_df), pcoa_df$Cluster)

representative_ids <- vapply(ids_by_group, function(ids) {
  ids <- sort(ids)
  within_group <- distance_matrix[ids, ids, drop = FALSE]
  mean_distance <- rowSums(within_group) / (length(ids) - 1)
  ids[which.min(mean_distance)]
}, character(1))

print(representative_ids)

# Export representatives
dna_unaligned <- ape::read.dna(
  "all_outlets_unaligned.fasta",
  format = "fasta",
  as.matrix = FALSE
)

representative_dna <- dna_unaligned[unname(representative_ids)]

ape::write.dna(
  representative_dna,
  file = "representative_sequences.fasta",
  format = "fasta"
)
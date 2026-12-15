---
title: Naive Bayes report
subtitle: Predicting employee departures with e1071
author:
  - Satcovschi Mihaela
  - Gonzalez Simon
date: HEG — Cours 62_62 Data Mining — 8 décembre 2026
---

# Naive Bayes report

## Predicting employee departures with e1071

### Executive summary

This report applies the Naive Bayes classifier to 10,000 employee records in
order to predict the target outcome `left`. The population is imbalanced:
7,619 employees (76.19%) stayed and 2,381 (23.81%) left. A classifier that
always predicts `stayed` would therefore already reach 76.19% accuracy; this
majority-class rate is the reference used throughout the report.

The evaluation uses five reproducible random splits, each with two thirds of
the data for training and one third for testing. Naive Bayes reaches a mean
accuracy (TBC, *taux de bien classés*) of **84.21%**, with a standard deviation
of 0.94 percentage points, against a mean majority-class baseline of
**76.02%**. The improvement is about 8.2 percentage points and is observed in
all five runs. The model is therefore clearly better than the baseline.
Accuracy alone, however, hides an asymmetric behaviour: specificity for
employees who stayed is 92.57%, whereas sensitivity for employees who left is
only 57.75%. The model recognises stayers very well but misses about 42% of
leavers.

The final model is also interpretable. For the qualitative attribute
`salary`, Naive Bayes learns the conditional distributions $P(salary\mid class)$ and the prior $P(class)$; applying Bayes' theorem recovers exactly
the departure probabilities estimated in TP1 (29.97% for low salary, 20.09%
for medium salary and 6.08% for high salary). For the quantitative attribute
`satisfaction_level`, the model stores the class-conditional means and
standard deviations already computed in TP1-B (0.6673 and 0.2160 for
employees who stayed; 0.4435 and 0.2638 for employees who left) and uses them
as normal densities. A worked example on a uniformly randomly drawn employee shows how
the prior and the attribute likelihoods combine to produce a posterior
probability of 98.40% for the correct class `left`.

## 1. Objective and data

The objective is to train a Naive Bayes classifier on the HR dataset,
evaluate its predictive performance, and explain the model learned on the
full data. The analysis uses the supplied `HR_prediction-all.csv` dataset and
the `e1071` package.

The dataset contains 10,000 instances and 11 columns. There are no missing
values and no duplicate rows. The target variable is `left`: it is
qualitative, with value `0` meaning that the employee stayed and value `1`
meaning that the employee left. The column `Id` is a record identifier and is
removed before modelling because it has no employee meaning.

| Attribute | Type | Interpretation |
|---|---|---|
| `Id` | Quantitative | Record identifier (removed) |
| `satisfaction_level` | Quantitative | Satisfaction score, between 0 and 1 |
| `last_evaluation` | Quantitative | Latest evaluation score, between 0 and 1 |
| `number_project` | Quantitative | Number of projects |
| `average_montly_hours` | Quantitative | Average monthly hours |
| `time_spend_company` | Quantitative | Tenure in the company |
| `Work_accident` | Qualitative | Whether a work accident occurred |
| `left` | Qualitative | Target outcome: stayed or left |
| `promotion_last_5years` | Qualitative | Whether a promotion occurred |
| `department` | Qualitative | Department |
| `salary` | Qualitative | Low, medium or high salary category |

The target distribution is imbalanced, with 76.19% of employees staying and
23.81% leaving:

| Class | Employees | Proportion |
|---|---:|---:|
| `stayed` (0) | 7,619 | 76.19% |
| `left` (1) | 2,381 | 23.81% |
| Total | 10,000 | 100.00% |

The types are declared explicitly with the `colClasses` argument of
`read.table`, as required by the TP. Quantitative attributes are numeric or
integer; qualitative attributes and the target are factors. Column roles are
supplied as indices: `targetIndex` identifies the target column and
`ignoredIndexes` lists the columns that must not be used as predictors (here
the identifier column). No column name is hard-coded in the evaluation or
training functions, so the procedure can be reused on another dataset by
changing the indices and the `colClasses` vector.

## 2. Evaluation protocol

The original dataset is divided into two parts: two thirds for training and
one third for testing. The procedure is repeated five times with different
random partitions. A seed is set before each partition so that the experiment
is reproducible: the seeds are 2027, 2028, 2029, 2030 and 2031.

The evaluation is implemented in the notebook as the general function
`evaluateModel()`. It receives the dataset, the **target column index**
(`targetIndex`), a model-fitting function (`fitFun`), an optional positive
class (`positiveClass`), an optional list of ignored column indexes
(`ignoredIndexes`), the number of runs (`runs`), the training proportion
(`trainProp`) and a base seed (`seed`). The function derives the target name
and the class levels from `targetIndex`, builds the formula from the predictor
columns not listed in `ignoredIndexes`, and returns the metrics for each run
together with their mean and standard deviation:

- **accuracy (TBC):** proportion of correctly classified test instances;
- **majority baseline:** proportion of the most frequent class in the same
  test set, i.e. the accuracy of a classifier that always predicts `stayed`;
- **sensitivity for leavers:** $P(\text{predicted left}\mid\text{actual left})$, the proportion of leavers that are detected;
- **specificity for stayers:** $P(\text{predicted stayed}\mid\text{actual stayed})$, the proportion of stayers that are correctly recognised;
- **precision for leavers:** $P(\text{actual left}\mid\text{predicted left})$, the proportion of predicted leavers who really left.

For each split, the model is fitted by passing `naiveBayes` as the
`fitFun` argument and applied to the test set with `predict`. The same
evaluation function can evaluate another algorithm by passing its fitting
function (e.g. `rpart`) instead of `naiveBayes`, and another dataset by
changing `targetIndex` and `ignoredIndexes`; the splitting, metric and
reporting code remain unchanged. For this dataset, the target is column 8,
the identifier is column 1, and the positive class is `"1"` (employees who
left).

## 3. Predictive performance

Table 1 reports the five runs. Accuracy is always above the majority-class
baseline of the corresponding test set.

| Run | Accuracy (TBC) | Majority baseline | Sensitivity (left) | Specificity (stayed) | Precision (left) |
|---:|---:|---:|---:|---:|---:|
| 1 | 83.71% | 76.30% | 55.44% | 92.49% | 69.63% |
| 2 | 83.74% | 76.09% | 56.59% | 92.27% | 69.71% |
| 3 | 85.39% | 77.23% | 63.11% | 91.96% | 69.83% |
| 4 | 85.00% | 74.96% | 59.88% | 93.40% | 75.19% |
| 5 | 83.17% | 75.49% | 53.73% | 92.73% | 70.58% |
| **Mean** | **84.21%** | **76.02%** | **57.75%** | **92.57%** | **70.99%** |
| **Std. dev.** | **0.94** | **0.86** | **3.74** | **0.54** | **2.38** |

The run-by-run difference between Naive Bayes and the majority baseline lies
between 7.4 and 10.0 percentage points. The mean improvement is 8.2 points.
The result is stable: the standard deviation of accuracy is below one
percentage point, and every run is above its baseline.

\begin{center}
\begin{minipage}{0.86\textwidth}
\centering
\includegraphics[width=\textwidth]{figures/nb-accuracy.png}

\textit{Figure 1: Naive Bayes accuracy and majority-class baseline for the five random splits.}
\end{minipage}
\end{center}

### Is the performance acceptable?

Yes, but with an important qualification. Naive Bayes learns useful structure
and consistently beats the majority-class classifier, so its TBC is not
obtained by simply reproducing the class imbalance. The model is also very
good at recognising employees who stay: specificity is 92.57%. However,
sensitivity for leavers is only 57.75%, which means that about 42% of the
employees who actually leave are predicted as staying. For an HR retention
problem, this type of error is often the most costly one. The TBC therefore
overstates the operational usefulness of the model: a deployment decision
should also consider sensitivity, precision and the cost of the two types of
error. As a baseline and as an interpretable model, however, Naive Bayes is
clearly acceptable.

## 4. The final model learned on all the data

The final model is trained on the complete dataset. Naive Bayes applies Bayes'
theorem and assumes that the attributes are conditionally independent given
the class:

$$
P(C\mid A_1,\ldots,A_p) \;\propto\; P(C)\prod_{j=1}^{p}P(A_j\mid C).
$$

The model therefore consists of two parts: the prior $P(C)$ and the
conditional distributions $P(A_j\mid C)$ for every attribute and every
class.

### 4.1 Prior distribution

| Class | Count | Prior $P(C)$ |
|---|---:|---:|
| `stayed` | 7,619 | 76.19% |
| `left` | 2,381 | 23.81% |

The prior is the class distribution in the training data. It is the starting
point of every classification: before observing the attributes, an employee
is much more likely to have stayed than to have left.

### 4.2 Conditional distributions of qualitative attributes

For a qualitative attribute, `e1071` stores a frequency table. Table 2 gives
the conditional distribution of `salary` inside each class.

| Salary | $P(salary\mid stayed)$ | $P(salary\mid left)$ |
|---|---:|---:|
| high | 9.74% | 2.02% |
| low | 44.90% | 61.49% |
| medium | 45.36% | 36.50% |

The pattern is clear: low salary is over-represented among leavers (61.49%
against 44.90%), while high salary is under-represented (2.02% against
9.74%). This is a conditional distribution of the attribute given the class,
not a departure probability; the link with $P(left\mid salary)$ is made
explicit in Section 5.1.

The other qualitative attributes are stored in the same way. Among employees
who stayed, 82.39% had no work accident and 2.61% had a promotion in the last
five years; among employees who left, the corresponding proportions are
95.09% and 0.50%. The department distribution also differs: for example,
`management` represents 4.66% of stayers but only 2.73% of leavers, whereas
`technical` represents 17.35% of stayers and 19.28% of leavers. These
differences are modest compared with salary, but they contribute to the
likelihood of each class.

### 4.3 Conditional distributions of quantitative attributes

For a quantitative attribute, Naive Bayes assumes a normal distribution
inside each class and stores only the conditional mean and standard
deviation. Table 3 reports these quantities for the five quantitative
attributes.

| Attribute | Class | Mean $\mu_{A\mid C}$ | Std. dev. $\sigma_{A\mid C}$ |
|---|---|---:|---:|
| `satisfaction_level` | stayed | 0.6673 | 0.2160 |
| `satisfaction_level` | left | 0.4435 | 0.2638 |
| `last_evaluation` | stayed | 0.7174 | 0.1628 |
| `last_evaluation` | left | 0.7182 | 0.1984 |
| `number_project` | stayed | 3.7853 | 0.9815 |
| `number_project` | left | 3.8429 | 1.8114 |
| `average_montly_hours` | stayed | 198.77 | 45.70 |
| `average_montly_hours` | left | 206.83 | 60.85 |
| `time_spend_company` | stayed | 3.3739 | 1.5631 |
| `time_spend_company` | left | 3.8778 | 0.9829 |

The largest separation is obtained by `satisfaction_level`: the mean is
0.6673 for employees who stayed and 0.4435 for employees who left. The
standard deviation is also larger for leavers, which reflects a more spread
out distribution. `time_spend_company` and `average_montly_hours` also
differ, but less sharply. `last_evaluation` has almost the same mean in both
classes, so it contributes little by itself. These statistics are exactly the
quantities studied in TP1-B; Section 5.2 makes the connection explicit.

## 5. Understanding and explaining the model

### 5.1 How Naive Bayes handles qualitative attributes

For a qualitative attribute $A$ and a class $C=c$, `e1071` estimates

$$
P(A=a\mid C=c)=\frac{\text{number of training instances with }A=a\text{ and }C=c}
{\text{number of training instances with }C=c}.
$$

The model thus stores one frequency table per qualitative attribute. The
prior $P(C)$ is stored separately. Figure 2 shows the two objects learned
for `salary`: the prior distribution of the class and the conditional
distribution of salary inside each class.

\begin{center}
\begin{minipage}{0.94\textwidth}
\centering
\includegraphics[width=\textwidth]{figures/nb-qualitative-salary.png}

\textit{Figure 2: Prior $P(class)$ (left) and conditional distribution $P(salary\mid class)$ (right) learned by Naive Bayes.}
\end{minipage}
\end{center}

The relation with TP1 is direct. TP1 estimated the marginal distribution $P(salary)$ and the conditional departure probability $P(left\mid salary)$. Naive Bayes estimates the reverse conditional $P(salary\mid left)$ together with the prior $P(left)$. The two views are linked by Bayes' theorem:

$$
P(left\mid salary)=\frac{P(salary\mid left)\,P(left)}{P(salary)}.
$$

Applying this formula to the learned model gives the values in Table 4. They
are identical to those obtained directly in TP1.

| Salary | $P(salary\mid stayed)$ | $P(salary\mid left)$ | $P(salary)$ | $P(left\mid salary)$ from NB | TP1 estimate |
|---|---:|---:|---:|---:|---:|
| high | 9.74% | 2.02% | 7.90% | 6.08% | 6.08% |
| low | 44.90% | 61.49% | 48.85% | 29.97% | 29.97% |
| medium | 45.36% | 36.50% | 43.25% | 20.09% | 20.09% |

The equivalence is exact because the model is trained on the same data and
because qualitative attributes are estimated by plain frequencies. The
advantage of the Naive Bayes parameterisation is that the conditional tables
$P(A\mid C)$ can be reused with any prior and combined with the other
attributes, whereas a direct estimate of $P(C\mid A)$ would have to be
recomputed for every combination of attributes.

### 5.2 How Naive Bayes handles quantitative attributes

For a quantitative attribute $A$, Naive Bayes does not build a frequency
table. It assumes that, inside each class, $A$ follows a normal distribution
and estimates its conditional mean and standard deviation. The conditional
density is

$$
P(a\mid C)=\frac{1}{\sigma_{A\mid C}\sqrt{2\pi}}
\exp\!\left(-\frac{(a-\mu_{A\mid C})^2}{2\sigma_{A\mid C}^2}\right).
$$

The quantities stored by `e1071` are exactly the conditional means and
variances computed in TP1-B. Table 5 compares the two sets of values for
`satisfaction_level`; the standard deviation stored by `e1071` is simply the
square root of the variance computed in TP1-B.

| Class | Mean, TP1-B | Variance, TP1-B | Mean, NB | Std. dev., NB | Variance, NB |
|---|---:|---:|---:|---:|---:|
| stayed | 0.6673 | 0.04666 | 0.6673 | 0.2160 | 0.04666 |
| left | 0.4435 | 0.06961 | 0.4435 | 0.2638 | 0.06961 |

Figure 3 overlays the normal density estimated by Naive Bayes on the
conditional histogram of the real data for each class.

\begin{center}
\begin{minipage}{0.94\textwidth}
\centering
\includegraphics[width=\textwidth]{figures/nb-quantitative-satisfaction.png}

\textit{Figure 3: Conditional histograms of \texttt{satisfaction\_level} and normal densities estimated by Naive Bayes (blue: stayed; red: left).}
\end{minipage}
\end{center}

The normal approximation is reasonable but not perfect. The mean and the
variance are captured correctly, and the density for leavers is shifted to
the left and is wider than the density for stayers. However, the real
distribution is bounded between 0 and 1 and shows a noticeable concentration
near 0 for leavers, which a symmetric normal density cannot reproduce exactly.
The model therefore smooths over the finer shape of the empirical
distribution. This is the price of the Gaussian assumption, but the main
signal — leavers tend to have lower satisfaction — is preserved.

The comparison with TP1-B is important: TP1-B described the data with
conditional means, variances and histograms; Naive Bayes turns those same
descriptive quantities into the parameters of a generative model. The
descriptive analysis and the classifier are therefore based on the same
summary statistics.

### 5.3 How the model classifies one instance

A training instance is drawn uniformly at random from all employees with a
fixed seed (23) so that the example is reproducible, without conditioning on
the class. For this seed, the selected employee belongs to the `left` class.
The employee has the following attributes (Table 6):

| Attribute | Value |
|---|---|
| `satisfaction_level` | 0.10 |
| `last_evaluation` | 0.98 |
| `number_project` | 6 |
| `average_montly_hours` | 265 |
| `time_spend_company` | 4 |
| `Work_accident` | 0 |
| `promotion_last_5years` | 0 |
| `department` | technical |
| `salary` | low |
| Actual class | `left` |

Naive Bayes computes the log joint score of each class by adding the log
prior to the log-likelihood of every attribute. For a qualitative attribute,
the likelihood is the conditional frequency $P(value\mid class)$; for a
quantitative attribute, it is the normal density at the observed value. Table
7 reports the contributions.

| Attribute | Value | $\log P(value\mid stayed)$ | $\log P(value\mid left)$ |
|---|---:|---:|---:|
| `satisfaction_level` | 0.10 | $-2.835$ | $-0.434$ |
| `last_evaluation` | 0.98 | $-0.405$ | $-0.172$ |
| `number_project` | 6 | $-3.446$ | $-2.222$ |
| `average_montly_hours` | 265 | $-5.791$ | $-5.484$ |
| `time_spend_company` | 4 | $-1.446$ | $-0.909$ |
| `Work_accident` | 0 | $-0.194$ | $-0.050$ |
| `promotion_last_5years` | 0 | $-0.026$ | $-0.005$ |
| `department` | technical | $-1.751$ | $-1.646$ |
| `salary` | low | $-0.801$ | $-0.486$ |
| **Log prior** | | **$-0.272$** | **$-1.435$** |
| **Log joint score** | | **$-16.967$** | **$-12.845$** |

The prior strongly favours `stayed`: $\log P(stayed)=-0.272$ against
$\log P(left)=-1.435$. This is expected because 76.19% of employees stayed.
The attributes then modify this initial preference:

- `satisfaction_level = 0.10` is much more likely under `left`
  ($-0.434$) than under `stayed` ($-2.835$). Low satisfaction is the
  strongest signal in favour of leaving.
- `last_evaluation = 0.98` and `number_project = 6` are also slightly more
  plausible under `left` ($-0.172$ against $-0.405$, and $-2.222$ against
  $-3.446$); leavers have a larger variance and a slightly higher mean
  number of projects.
- `average_montly_hours = 265` and `time_spend_company = 4` both favour
  `left`, with contributions of $-5.484$ against $-5.791$ and $-0.909$
  against $-1.446$.
- `salary = low` favours `left` ($-0.486$ against $-0.801$), because low
  salary is more frequent among employees who left (61.49% against 44.90%).
  The other attributes have smaller contributions.

After adding all contributions, the log joint score is $-16.967$ for
`stayed` and $-12.845$ for `left`. Normalising the exponentials gives the
posterior probabilities:

| Class | Posterior probability |
|---|---:|
| `stayed` | 1.60% |
| `left` | 98.40% |

The model therefore predicts `left`, which is the correct class, and
`predict(..., type = "raw")` returns the same probabilities. This example
illustrates the two ingredients of Naive Bayes: the prior captures the global
class imbalance, while the conditional distributions let the observed
attributes overturn that prior when the evidence is strong enough. It also
shows why the model is interpretable: each attribute contribution can be read
separately and related to a concrete quantity of the employee record.

## 6. Conclusion

Naive Bayes is a simple, fast and interpretable classifier. On this dataset it
reaches a mean TBC of 84.21%, about 8.2 percentage points above the
majority-class baseline of 76.02%, and the improvement is consistent over
five reproducible random splits. The model is particularly effective at
recognising employees who stay (specificity 92.57%), but it detects only
57.75% of leavers. The TBC alone therefore overstates its usefulness for a
retention problem; sensitivity, precision and the cost of the two error types
should also be considered.

The theoretical analysis explains how the model works. Qualitative attributes
are handled with conditional frequency tables $P(A\mid C)$; quantitative
attributes are handled with class-conditional normal densities whose
parameters are the conditional means and standard deviations already computed
in TP1-B. The prior and the conditional distributions are combined through
Bayes' theorem and the conditional independence assumption. The worked
example on one employee shows how strong attribute evidence — especially low
satisfaction — can overturn an unfavourable prior and lead to a posterior
probability of 98.40% for the correct class.

The main limitations are the Gaussian assumption for quantitative attributes,
which is only approximate for bounded or skewed variables, and the conditional
independence assumption, which ignores correlations between attributes. These
limitations do not prevent Naive Bayes from being a strong baseline and a
useful interpretable model for this HR prediction problem.
